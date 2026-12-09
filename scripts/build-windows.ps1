<#
.SYNOPSIS
  Build the Windows x64 CLI and desktop installers from a patched FreeHand source tree.
  Designed for native Windows runners (GitHub Actions windows-latest); no Wine required.

.PARAMETER Source
  Path to the patched FreeHand source tree (after apply_windows_patch.py).

.PARAMETER Out
  Output directory for the three distributable archives.

.EXAMPLE
  powershell -File scripts/build-windows.ps1 -Source build-src -Out dist
#>
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Out
)

$ErrorActionPreference = 'Stop'
$Source = (Resolve-Path $Source).Path
$Out = Join-Path (Get-Location) $Out
New-Item -ItemType Directory -Force -Path $Out | Out-Null

Write-Host "==> Source : $Source"
Write-Host "==> Output : $Out"

# --- Read version from the source (single source of truth) -------------------
$initPy = Get-Content (Join-Path $Source 'src/freehand/__init__.py') -Raw
if ($initPy -match '__version__\s*=\s*"([^"]+)"') {
    $version = $Matches[1]
} else {
    throw 'Could not read __version__ from src/freehand/__init__.py'
}
Write-Host "==> Version: $version"

# --- 1. Build the standalone CLI with PyInstaller ----------------------------
Write-Host '==> [1/3] Installing Python dependencies'
python -m pip install --disable-pip-version-check --quiet pyinstaller
python -m pip install --disable-pip-version-check --quiet $Source

Write-Host '==> [2/3] PyInstaller onedir CLI'
Push-Location $Source
try {
    python -m PyInstaller --noconfirm --clean --onedir --name freehand `
        --distpath desktop/runtime --workpath desktop/.pyinstaller --specpath desktop/.pyinstaller `
        --collect-all freehand --collect-all anthropic --collect-all prompt_toolkit --collect-all rich `
        --hidden-import freehand.terminal_child --hidden-import freehand.acp_mcp `
        --hidden-import freehand.__main__ desktop/bundle_entry.py
} finally {
    Pop-Location
}

$cliExe = Join-Path $Source 'desktop/runtime/freehand/freehand.exe'
if (-not (Test-Path $cliExe)) { throw "PyInstaller did not produce $cliExe" }
& $cliExe --version

# --- 2. Build the desktop app (NSIS installer + portable zip) ----------------
Write-Host '==> [3/3] electron-builder --win nsis zip --x64'
Push-Location (Join-Path $Source 'desktop')
try {
    npm ci
    $env:CSC_IDENTITY_AUTO_DISCOVERY = 'false'
    npx electron-builder --win nsis zip --x64 --publish never
} finally {
    Pop-Location
}

$dist = Join-Path $Source 'desktop/dist'
$installer = Get-ChildItem -Path $dist -Filter '*.exe' | Select-Object -First 1
$desktopZip = Get-ChildItem -Path $dist -Filter '*.zip' | Select-Object -First 1
if (-not $installer -or -not $desktopZip) {
    throw "electron-builder did not produce both an .exe and a .zip in $dist"
}

# --- 3. Package the standalone CLI zip ---------------------------------------
$cliZip = Join-Path $Out "Freehand-CLI-$version-win-x64.zip"
Write-Host "==> Packaging CLI zip: $cliZip"
Compress-Archive -Path (Join-Path $Source 'desktop/runtime/freehand') `
    -DestinationPath $cliZip -CompressionLevel Optimal -Force

# --- 4. Collect all three distributables + checksums -------------------------
$finalExe = Join-Path $Out "Freehand-$version-win-x64.exe"
$finalZip = Join-Path $Out "Freehand-$version-win-x64.zip"
Copy-Item $installer.FullName $finalExe -Force
Copy-Item $desktopZip.FullName $finalZip -Force

Get-ChildItem $Out -File | ForEach-Object {
    $hash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower()
    "$hash  $($_.Name)"
} | Set-Content (Join-Path $Out 'SHA256SUMS.txt')

Write-Host '==> Build complete:'
Get-ChildItem $Out -File | Select-Object Name, Length | Format-Table -AutoSize
Write-Host "VERSION=$version"
