<p align="center">
  <img src="docs/assets/freehand-web.png" alt="Freehand. Give the model a freehand!" width="720">
</p>

<p align="center">
  <a href="https://github.com/jangviktor-web/FreeHand-Windows/releases"><img alt="Release" src="https://img.shields.io/badge/release-v0.1.4-FF8A2A?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/microsoft/FreeHand"><img alt="Upstream" src="https://img.shields.io/badge/upstream-microsoft%2FFreeHand-0E9FD8?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/jangviktor-web/FreeHand-Windows/blob/main/LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-3A78FF?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/jangviktor-web/FreeHand-Windows"><img alt="Platform: Windows x64" src="https://img.shields.io/badge/platform-Windows%20x64-0078D4?style=for-the-badge&logo=windows&logoColor=white&labelColor=0B0B0C"></a>
  <a href="README.zh-CN.md"><img alt="简体中文" src="https://img.shields.io/badge/简体中文-支持-3A78FF?style=for-the-badge&labelColor=0B0B0C"></a>
</p>

<p align="center"><b>English</b> · <a href="README.zh-CN.md">简体中文</a></p>

# Freehand for Windows (unofficial)

> 🪟 **Unofficial Windows x64 port** of [microsoft/FreeHand](https://github.com/microsoft/FreeHand). Upstream officially supports only macOS and Linux and hard-blocks `win32` in its source. This repo applies a minimal patch set and cross-compiles the CLI with Wine to produce native Windows binaries. Not affiliated with or endorsed by Microsoft.

**An agent harness that leaves the decisions to the model.**

Freehand gives a frontier model a runtime description of about 200 words, one `bash` tool, and control over its own context. This build brings the same experience to Windows: a native `freehand.exe` CLI and an Electron desktop app, with a **Chinese-language interface**.

[Quick start](#quick-start) · [Screenshots](#screenshots) · [中文说明](README.zh-CN.md) · [Upstream docs](https://github.com/microsoft/FreeHand#readme) · [Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases)

> ⚠️ **Alpha. Freehand has no sandbox:** the model's commands run with your permissions and nothing asks first. Use a container or VM for code you do not trust, and read the [upstream security model](https://github.com/microsoft/FreeHand/blob/main/docs/security.md). Windows builds here are **unsigned** — SmartScreen will prompt; choose *More info → Run anyway*.

## Screenshots

**Web interface** — running natively on Windows from the bundled CLI (`freehand web`):

<p align="center">
  <img src="docs/assets/freehand-web.png" width="900" alt="Freehand web interface on Windows: a dark workspace with a conversation sidebar, project list, service picker (ChatGPT, OpenAI, Anthropic, More services), and a prompt box.">
  <br>
  <sub>The Windows build serving the web UI locally; open the one-time URL printed in the terminal.</sub>
</p>

**Command line** — `freehand.exe --help` in PowerShell:

<p align="center">
  <img src="docs/assets/freehand-cli.png" width="900" alt="PowerShell window showing freehand.exe --help with subcommands: login, logout, status, models, sessions, trace, skills, mcp, acp, web, stats, doctor, gc, update, check.">
  <br>
  <sub>The native PE32+ x64 CLI. All upstream subcommands are available.</sub>
</p>

## News

- **[2026.12]** Built **v0.1.4 Preview** from upstream commit `114545c` — security update + ACP sessions.
- **[2026.12]** Added native Windows x64 builds (NSIS installer, portable zip, standalone CLI).

## Install

Download from [GitHub Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases). No administrator rights required; everything is portable.

| File | Size | Description |
|---|---|---|
| `Freehand-0.1.4-win-x64.exe` | 139 MB | NSIS installer → `%LOCALAPPDATA%\Programs\Freehand`, with uninstaller |
| `Freehand-0.1.4-win-x64.zip` | 173 MB | Portable build — unzip and run `Freehand.exe` |
| `Freehand-CLI-0.1.4-win-x64.zip` | 26 MB | CLI only — `freehand.exe` + `_internal\` |

Verify with SHA-256. The authoritative checksums ship with each Release as
[`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/latest/download/SHA256SUMS.txt)
(and are regenerated on every automated build):

```powershell
Get-FileHash .\Freehand-0.1.4-win-x64.zip -Algorithm SHA256
# Compare the result with the SHA256SUMS.txt from the same Release.
```

> **Requires Git for Windows** for the `bash` tool that agent commands run through. Install [Git for Windows](https://git-scm.com/download/win) and make sure `where bash` resolves. Without it you can still chat, but the model cannot execute commands.

## Quick start

### Terminal

Unzip `Freehand-CLI-0.1.4-win-x64.zip` and keep the whole `freehand\` folder intact (PyInstaller onedir layout — `freehand.exe` and `_internal\` must stay together):

```powershell
cd path\to\freehand
.\freehand.exe login            # Continue with ChatGPT (Plus or Pro); or: login openai | anthropic
cd your\project
.\freehand.exe                  # interactive session in this directory
.\freehand.exe -c               # continue the last session here
.\freehand.exe -p "fix the failing test"   # headless: summary on stdout
.\freehand.exe web              # the same sessions in a browser window
```

### Desktop app (beta)

Unzip `Freehand-0.1.4-win-x64.zip` and double-click `Freehand.exe`. SmartScreen will warn because the build is unsigned — choose **More info → Run anyway**. The desktop app puts files, changes, Git and a terminal next to the conversation, and shares sessions and settings with the CLI.

### 简体中文

The interface supports Chinese. Pick **简体中文** at first launch or switch it in settings; the full Chinese guide is [README.zh-CN.md](README.zh-CN.md).

## What's new in 0.1.4

- **Security fix:** `freehand web` no longer stores its token in a cookie (other same-machine ports could read it); page-local storage + header instead. `doctor` now hides proxy passwords.
- **ACP sessions:** `freehand acp` speaks Agent Client Protocol v1, so editors can drive Freehand directly.
- Desktop bundled CLI now starts the MCP worker correctly; plus fixes for Copilot sign-in, model list User-Agent, parallel tool results, undo/rewind, image preview and math rendering.

## Build from source

See [Freehand-0.1.4-Windows-构建说明.md](Freehand-0.1.4-Windows-构建说明.md). The complete Windows adaptation is a 6-file patch at [freehand-windows.patch](freehand-windows.patch).

The [automated workflow](.github/workflows/build-windows.yml) builds natively on GitHub's `windows-latest` runner — no Wine needed: the CLI via PyInstaller `--onedir`, the desktop shell via `electron-builder --win nsis zip --x64`. To reproduce locally, run `python scripts/apply_windows_patch.py upstream` then `powershell -File scripts/build-windows.ps1 -Source upstream -Out dist`.

## Automatic updates

Windows builds stay in sync with upstream automatically:

- [`upstream/`](upstream/) is a pristine mirror of microsoft/FreeHand `main`; the exact commit is in [`.upstream-commit`](upstream/.upstream-commit).
- A scheduled GitHub Actions workflow polls upstream every 6 hours. When a new commit appears it syncs the source, applies the [idempotent Windows patch](scripts/apply_windows_patch.py), rebuilds on `windows-latest`, and publishes/updates the [GitHub Release](https://github.com/jangviktor-web/FreeHand-Windows/releases).
- You can also trigger it manually via **Actions → Auto-build Windows client → Run workflow** (optionally force a rebuild).

The patch is anchor-based rather than line-number-based, so routine upstream edits do not break it; if an anchor ever moves, the workflow fails loudly with a clear message instead of silently producing a bad build.

## Disclaimer

This is an **unofficial community port**, provided without warranty. Not recommended for production use. Upstream project copyright belongs to Microsoft and follows its original license. Use at your own risk.

## License

MIT — same as upstream. See [LICENSE](LICENSE).
