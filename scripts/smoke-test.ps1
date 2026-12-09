<#
.SYNOPSIS
  Pre-release smoke test for the packaged Windows Freehand CLI.

.DESCRIPTION
  PyInstaller / electron-builder only prove the package BUILDS — they cannot catch
  Windows-only runtime crashes. In 0.1.5 two such bugs reached a Release unnoticed:
    * doctor crashed on os.getuid()  (absent on Windows, added by the private-home check)
    * status symbols U+2717 / U+2713 raised UnicodeEncodeError on the cp1252 console
  This script actually RUNS the packaged exe on the native Windows runner and fails
  on any Python traceback or unexpected non-zero exit, so a broken build is blocked
  before it is uploaded to the Release. It is deliberately dependency-free and
  offline (no API key, no network) except for the exe itself.

.PARAMETER CliExe
  Path to the packaged freehand.exe, e.g.
  upstream/desktop/runtime/freehand/freehand.exe

.PARAMETER ExpectedVersion
  Version string that --version must contain, e.g. 0.1.5.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File scripts/smoke-test.ps1 `
    -CliExe upstream/desktop/runtime/freehand/freehand.exe -ExpectedVersion 0.1.5
#>
param(
    [Parameter(Mandatory = $true)][string]$CliExe,
    [Parameter(Mandatory = $true)][string]$ExpectedVersion
)

$ErrorActionPreference = 'Stop'
# Use the .NET temp path rather than $env:TEMP, which can be unset in some shells.
$tmpRoot = [System.IO.Path]::GetTempPath()

$CliExe = (Resolve-Path $CliExe).Path
if (-not (Test-Path $CliExe)) { throw "Packaged CLI not found: $CliExe" }

# Isolate all state so the test never touches a real user's ~/.freehand.
$smokeHome = Join-Path $tmpRoot ('freehand-smoke-' + [guid]::NewGuid().ToString('N'))
$env:FREEHAND_HOME = $smokeHome
Write-Host "==> FREEHAND_HOME = $smokeHome"

function Invoke-Smoke {
    param(
        [string]$Label,
        [string[]]$CliArgs,
        [switch]$MustSucceed
    )

    $tag = ($Label -replace '[^A-Za-z0-9]', '')
    $outFile = Join-Path $tmpRoot "fh-smoke-$tag-out.txt"
    $errFile = Join-Path $tmpRoot "fh-smoke-$tag-err.txt"

    Write-Host "==> smoke [$Label]: freehand $($CliArgs -join ' ')"
    # Start-Process keeps stdout/stderr under our control: PowerShell must not
    # turn a native non-zero exit into a terminating ErrorRecord before we can
    # inspect the exit code and the traceback ourselves.
    $proc = Start-Process -FilePath $CliExe -ArgumentList $CliArgs -Wait -PassThru `
        -RedirectStandardOutput $outFile -RedirectStandardError $errFile -NoNewWindow
    $code = $proc.ExitCode

    $text = ''
    if (Test-Path $outFile) { $text += (Get-Content $outFile -Raw) }
    if (Test-Path $errFile) { $text += "`n" + (Get-Content $errFile -Raw) }

    # A Python traceback is exactly the class of bug this test exists to catch.
    if ($text -match 'Traceback \(most recent call last\)') {
        Write-Host "SMOKE FAIL [$Label]: Python traceback detected" -ForegroundColor Red
        Write-Host $text
        throw "Smoke test failed: $Label crashed with a Python traceback"
    }

    if ($MustSucceed -and $code -ne 0) {
        Write-Host "SMOKE FAIL [$Label]: exit code $code" -ForegroundColor Red
        Write-Host $text
        throw "Smoke test failed: $Label exited with code $code"
    }

    Write-Host "    exit=$code, output=$($text.Length) chars"
    return $text
}

try {
    # 1. Version — the cheapest proof that the exe starts at all.
    $versionOut = Invoke-Smoke -Label 'version' -CliArgs @('--version') -MustSucceed
    if ($versionOut -notmatch [regex]::Escape($ExpectedVersion)) {
        throw "Smoke test failed: --version did not report '$ExpectedVersion'`n$versionOut"
    }
    Write-Host "    version OK: $ExpectedVersion"

    # 2. Help — proves the CLI dispatcher and subcommands are registered.
    $helpOut = Invoke-Smoke -Label 'help' -CliArgs @('--help') -MustSucceed
    if ($helpOut.Trim().Length -lt 80) {
        throw "Smoke test failed: --help produced suspiciously little output`n$helpOut"
    }
    Write-Host '    help OK: subcommands registered'

    # 3. doctor — offline self-check. This is the command that surfaced both
    #    0.1.5 Windows bugs (os.getuid + cp1252 encoding), so a traceback here
    #    is a hard fail. BUT doctor legitimately exits 1 on a fresh CI runner
    #    when credentials are not configured ("run freehand login") — that is a
    #    normal diagnostic result, not a crash. So do NOT require exit code 0;
    #    require that it actually reached its checks (traceback check above).
    $doctorOut = Invoke-Smoke -Label 'doctor' -CliArgs @('doctor')
    if ($doctorOut -notmatch 'git') {
        throw "Smoke test failed: doctor produced no diagnostic output`n$doctorOut"
    }
    Write-Host '    doctor OK: ran its checks (non-zero exit from missing credentials is expected)'

    # 4. status — likewise reads config/home-dir and may exit non-zero with no
    #    credentials; only a Python traceback means something is broken.
    Invoke-Smoke -Label 'status' -CliArgs @('status') | Out-Null

    Write-Host 'SMOKE TEST PASSED: CLI runs on native Windows with no runtime crash.' -ForegroundColor Green
}
finally {
    # Best-effort cleanup — a locked file must never fail the build.
    if (Test-Path $smokeHome) {
        Remove-Item -Recurse -Force $smokeHome -ErrorAction SilentlyContinue
    }
}
