<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/readme-header-dark.svg?v=bold-2">
    <img src="docs/assets/readme-header-light.svg?v=bold-2" alt="Freehand. Give the model a freehand!" width="640">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/jangviktor-web/FreeHand-Windows/releases"><img alt="Release" src="https://img.shields.io/badge/release-v0.1.5-FF8A2A?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/microsoft/FreeHand"><img alt="Upstream" src="https://img.shields.io/badge/upstream-microsoft%2FFreeHand-0E9FD8?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/jangviktor-web/FreeHand-Windows"><img alt="Windows x64" src="https://img.shields.io/badge/platform-Windows%20x64-0078D4?style=for-the-badge&logo=windows&logoColor=white&labelColor=0B0B0C"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-3A78FF?style=for-the-badge&labelColor=0B0B0C"></a>
</p>

<p align="center"><b>English</b> · <a href="README.zh-CN.md">简体中文</a></p>
<p align="center"><sub>This is an unofficial Windows port of [microsoft/FreeHand](https://github.com/microsoft/FreeHand), written in the style of the upstream README.</sub></p>

# Freehand for Windows x64 — Unofficial Native Port of microsoft/FreeHand

> 🪟 **Unofficial Windows x64 port.** Upstream officially supports only macOS and Linux and hard-blocks `win32`. This repo applies a minimal patch set and builds natively to produce a working Windows client. Not affiliated with or endorsed by Microsoft.

**An agent harness that leaves the decisions to the model.** Freehand for Windows is an unofficial native Windows x64 port of [microsoft/FreeHand](https://github.com/microsoft/FreeHand) — a `freehand.exe` CLI and Electron desktop app for AI coding agents. It ships one `bash` tool, MCP and ACP session support, a Simplified Chinese interface, and works with DeepSeek, Claude, OpenAI and other frontier models.

Freehand gives a frontier model three things: a runtime description of about 200 words, one `bash` tool, and control over its own context. Against Codex, Claude Code, Gemini CLI, OpenCode, Pi and DeepSeek Harness, on five benchmarks with three model families, it scored highest and cost least in every setting we ran, and was fastest on average ([results](#results), from upstream).

This Windows build ships a native `freehand.exe` CLI and an Electron desktop app, with a **Chinese-language interface**, sharing the same sessions and settings across terminal and desktop.

**Use it with a frontier model.** Freehand leaves the decisions to the model, so it pays off when the model can make them well: with weaker models, traditional harnesses still do better ([results](#results)).

[Quick start](#quick-start) · [Screenshots](#screenshots) · [The idea](#the-idea) · [Security](#security) · [Automatic updates](#automatic-updates) · [Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases) · [Upstream docs](https://github.com/microsoft/FreeHand#readme)

> Alpha. **Freehand has no sandbox:** the model's commands run with your permissions and nothing asks first. Use a container or VM for code you do not trust, and read the [upstream security model](https://github.com/microsoft/FreeHand/blob/main/docs/security.md). Windows builds here are **unsigned** — SmartScreen will prompt; choose *More info → Run anyway*.

<p align="center">
  <img src="docs/assets/demo.gif" alt="Freehand 0.1.5 Windows demo: Chinese UI, DeepSeek Hy4, and a real bash tool call." width="900">
  <br>
  <sub>42-second Windows demo — Chinese interface, DeepSeek Hy4, and a real <code>bash</code> tool call. <a href="docs/assets/demo.mp4">Download the original MP4 (6.5 MB)</a></sub>
</p>

## News

- **[2026.12]** 🪟 Added native Windows x64 builds: NSIS installer, portable zip, standalone CLI, plus GitHub Actions that follow upstream automatically.
- **[2026.12]** Built **v0.1.5 Preview** from upstream commit `c6cf586` — provider API keys stay with their own service, plus fixes for transcript edits, stalled streams and session locks.
- **[2026.12]** Built **v0.1.4 Preview** from upstream commit `114545c` — security update + ACP sessions.
- **[2026.12]** 📄 Upstream released the [Freehand paper](https://arxiv.org/abs/2612.02442) and open-sourced `freehand-ai` on [PyPI](https://pypi.org/project/freehand-ai/).
- 📜 Full version history: [Changelog](#changelog).

## Install

Supported platforms: **Windows x64** (native builds from this repo). Upstream officially supports macOS and Linux; its CLI and web UI also run in Linux under WSL2.

Download from [GitHub Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases). No administrator rights required; everything is portable.

| File | Size | Description |
|---|---|---|
| `Freehand-0.1.5-win-x64.exe` | 139 MB | NSIS installer → `%LOCALAPPDATA%\Programs\Freehand`, with uninstaller |
| `Freehand-0.1.5-win-x64.zip` | 173 MB | Portable build — unzip and run |
| `Freehand-CLI-0.1.5-win-x64.zip` | 26 MB | CLI only — `freehand.exe` |

Verify with SHA-256. Authoritative checksums ship with each Release as [`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/latest/download/SHA256SUMS.txt) (regenerated on every automated build):

```powershell
Get-FileHash .\Freehand-0.1.5-win-x64.zip -Algorithm SHA256
# Compare the result with the SHA256SUMS.txt from the same Release.
```

> **Requires Git for Windows** for the `bash` tool that agent commands run through. Install [Git for Windows](https://git-scm.com/download/win) and make sure `where bash` resolves. Without it you can still chat, but the model cannot execute commands.

## Quick start

### Terminal

Unzip `Freehand-CLI-0.1.5-win-x64.zip` and keep the whole `freehand\` folder intact (PyInstaller onedir layout — `freehand.exe` and `_internal\` must stay together):

```powershell
cd path\to\freehand
.\freehand.exe login            # Continue with ChatGPT (Plus or Pro); or an API key: login openai | anthropic
cd your\project
.\freehand.exe                  # interactive session in this directory
.\freehand.exe -c               # continue the last session here
.\freehand.exe -p "fix the failing test"   # headless: activity on stderr, final summary on stdout
.\freehand.exe web              # the same sessions in a browser window
```

Every command, key, slash command and setting is in the [upstream usage docs](https://github.com/microsoft/FreeHand/blob/main/docs/usage.md).

### Desktop app (beta)

<p align="center">
  <img src="docs/assets/freehand-cli.png" width="900" alt="PowerShell window showing freehand.exe --help with subcommands login, status, models, sessions, mcp, acp, web, doctor.">
  <br>
  <sub>The native PE32+ x64 CLI. All upstream subcommands are available.</sub>
</p>

The desktop app is optional. It puts files, changes, Git and a terminal next to the conversation, and shares sessions and settings with the terminal, so a session started in one continues in the other.

Unzip `Freehand-0.1.5-win-x64.zip` and double-click `Freehand.exe`. SmartScreen will warn because the build is unsigned — choose **More info → Run anyway**.

Sign in from the app, or with `freehand.exe login`. More in the [upstream desktop docs](https://github.com/microsoft/FreeHand/blob/main/desktop/README.md).

### Chinese interface

Pick **简体中文** at first launch, or switch it in settings. Functionality is identical to the English interface. Real screenshots from the Windows build:

<p align="center">
  <img src="docs/assets/zh-ui-chat.png" width="900" alt="Freehand Windows Chinese UI: new conversation, DeepSeek Hy4 model picker and the prompt box.">
</p>

<p align="center">
  <img src="docs/assets/zh-ui-settings-general.png" width="900" alt="Freehand Windows Chinese settings - General: progress updates, next-question suggestions, editor and notifications.">
</p>

<p align="center">
  <img src="docs/assets/zh-ui-settings-about.png" width="900" alt="Freehand Windows Chinese settings - About: Freehand 0.1.5, file locations and local service status.">
</p>

## Screenshots

**Web interface** — running natively on Windows from the bundled CLI (`freehand web`):

<p align="center">
  <img src="docs/assets/freehand-web.png" width="900" alt="Freehand web interface on Windows: dark theme with conversation and project lists, service picker (ChatGPT, OpenAI, Anthropic, More services), and a prompt box.">
</p>

**Command line** — `freehand.exe --help` in PowerShell:

<p align="center">
  <img src="docs/assets/freehand-cli.png" width="900" alt="PowerShell window showing the full freehand.exe --help output.">
</p>

## The idea

The Bitter Lesson says that knowledge hand-built into AI systems helps at first, then gets overtaken by general methods. Mainstream harnesses make many decisions for the model: prompts prescribe how to approach a task, tool sets and timeouts prescribe how to act, and threshold compaction decides what to remember — all before the model sees the task. For weaker models these are crutches; for frontier models they become cages. Freehand follows one principle: **give the model a shell, its own memory and a meter, and let it decide the rest.**

| Decision | Common harnesses | Freehand |
|---|---|---|
| How to approach a task (strategy) | Rules, workflows and reminders in a long system prompt | Purely descriptive runtime notes, no rules |
| Which tools to use (execution) | Dozens of pre-built tools | One `bash` tool the model constructs per task |
| How long a command runs (execution) | Fixed timeouts and polling intervals | The model sets each command's timeout, and can background work |
| What stays in context (memory) | Auto-compaction at a fixed threshold | The model manages its own context at runtime |

Optional compaction remains available but off by default. The model-facing surface stays deliberately small; the human-facing side is complete: desktop app (beta), browser UI (`freehand web`) and terminal UI, with streaming Markdown, interruption, sessions and resume, per-turn undo, model switching, cost and context display, and HTML export.

## Results

The following numbers are from upstream. Across 11 settings (five benchmarks; models GPT-6-astra, Claude Opus 5.5 and Gemini 4 Carbon), Freehand scored highest and cost least in every setting, with the shortest mean time per task. Versus first-party harnesses, it gained 5.1 percentage points and cut cost 45% on average. The Windows build reuses the same runtime, so behavior is identical.

| Benchmark | Model | Freehand (score · cost/task) | First-party harness (score · cost/task) |
|---|---|---|---|
| Terminal-Bench 4 | GPT-6-astra | **57.1%** · **$3.34** | Codex 54.6% · $6.13 |
| | Claude Opus 5.5 | **61.9%** · **$3.38** | Claude Code 54.9% · $4.91 |
| Terminal-Bench Science | GPT-6-astra | **63.8%** · **$8.54** | Codex 58.1% · $12.99 |
| Agents' Last Exam | GPT-6-astra | **67.5%** · **$2.06** | Codex 63.6% · $4.64 |
| OSWorld 2.1 | GPT-6-astra | **76.2%** · **$4.51** | Codex 68.3% · $15.33 |

With weaker models the result flips. Freehand targets frontier models; with smaller models, the model's own first-party harness may be a better fit. Other baselines, ablations and analysis are in the [upstream paper](https://arxiv.org/abs/2612.02442).

## Models and providers

| Provider | How to sign in |
|---|---|
| OpenAI (default) | `freehand.exe login` with a ChatGPT Plus or Pro plan, or `login openai` with an API key |
| Anthropic | `freehand.exe login anthropic`, then `--provider anthropic` |
| Any OpenAI Chat Completions-compatible endpoint | `--provider openai-chat --api-base <url> --api-key-env <VAR>` |
| Gateways such as LiteLLM, one key for several models | [upstream gateway docs](https://github.com/microsoft/FreeHand/blob/main/docs/gateway.md) |

Switch models mid-session with `/model`; the provider switches with it.

## Security

Freehand is a local tool that runs with your permissions. It has no sandbox and no confirmation prompts: you define the boundary outside Freehand, and inside it the model decides everything.

- Commands run as you, with access to your files, network, credentials and environment variables.
- On Windows the agent tool runs through `bash -lc`, so Git for Windows' Git Bash or WSL's bash must be on `PATH`.
- Repository contents are untrusted input. `AGENTS.md` and project skills are loaded only from folders you have trusted.
- No telemetry. Freehand talks only to your configured model service and MCP servers.
- These binaries are unsigned — download from this repo's Releases page and check the SHA-256.

The full security model is in the [upstream security docs](https://github.com/microsoft/FreeHand/blob/main/docs/security.md). Report vulnerabilities via [upstream SECURITY.md](https://github.com/microsoft/FreeHand/blob/main/SECURITY.md).

## Development

The upstream source mirror is in [`upstream/`](upstream/), with the exact commit recorded there. The Windows adaptation is [`freehand-windows.patch`](freehand-windows.patch).

The [automated workflow](.github/workflows/build-windows.yml) builds natively on GitHub's `windows-latest` runner — no Wine: the CLI via PyInstaller `--onedir`, the desktop shell via `electron-builder --win nsis zip --x64`. To reproduce locally:

```powershell
python scripts/apply_windows_patch.py upstream
powershell -File scripts/build-windows.ps1 -Source upstream -Out dist
powershell -File scripts/smoke-test.ps1 -CliExe upstream/desktop/runtime/freehand/freehand.exe -ExpectedVersion <version>
```

A **pre-release smoke test** actually runs the packaged CLI (`--version`, `--help`, `doctor`, `status`) on the native Windows runner and blocks the Release on any Python traceback or unexpected exit. See the [build notes](Freehand-0.1.5-Windows-%E6%9E%84%E5%BB%BA%E8%AF%B4%E6%98%8E.md) for the Windows-compatibility pitfalls it guards against.

## 🧭 About upstream

Freehand is part of Microsoft Research's [AgentOpt series](https://microsoft.github.io/SkillOpt/agentopt/), covering the parts of an agent system. This repo ports only the harness; upstream copyright belongs to Microsoft. See the [AgentOpt series page](https://microsoft.github.io/SkillOpt/agentopt/).

### Relationship to microsoft/FreeHand

This repository is an **independent repo**, not a GitHub fork — GitHub only records fork relationships at creation time, so an existing standalone repo cannot be converted into one. It is nonetheless linked to upstream in every practical way:

- **Homepage** points to [microsoft/FreeHand](https://github.com/microsoft/FreeHand); the description and topics name the upstream explicitly.
- **`upstream/`** mirrors upstream `main` verbatim, with the exact commit in [`upstream/.upstream-commit`](upstream/.upstream-commit).
- **Automation** polls upstream and rebuilds Windows binaries whenever upstream advances (see below).
- To follow upstream manually, add the remote and diff against it:

  ```bash
  git remote add upstream https://github.com/microsoft/FreeHand.git
  git fetch upstream
  git diff HEAD..upstream/main -- upstream/
  ```

## Automatic updates

- [`upstream/`](upstream/) is a pristine mirror of microsoft/FreeHand `main`.
- A scheduled GitHub Actions workflow polls upstream every 6 hours. On a new commit it syncs the source, applies the [idempotent Windows patch](scripts/apply_windows_patch.py), rebuilds on `windows-latest`, and publishes/updates the [GitHub Release](https://github.com/jangviktor-web/FreeHand-Windows/releases).
- You can also trigger it manually via **Actions → Auto-build Windows client → Run workflow** (optionally force a rebuild).

## Contributing

Issues and PRs are welcome — especially fixes when an upstream change breaks a patch anchor. See this repo's Issues.

## Changelog

Releases here track upstream and layer on a minimal Windows adaptation. Only Windows-relevant changes are listed below; for the full upstream history see [CHANGELOG.md](https://github.com/microsoft/FreeHand/blob/main/CHANGELOG.md).

### v0.1.5 (current) — upstream `c6cf586`

**Upstream**

- 🔒 Terminal control sequences: model replies, reasoning, commands and their output are stripped of control sequences before display, so a printed file or fetched page can no longer clear the screen, overdraw the interface or set the clipboard.
- 🔒 Private home directory: `~/.freehand` (or `FREEHAND_HOME`) is created with mode 0700, and directories left open by an earlier version are tightened on first use.
- Last-resort summary: with automatic summaries off, Freehand summarizes once only when the context would no longer fit, instead of ending the turn as *context full*.
- Fixes: mouse-copy keeps text as written, undo of a case-only rename, leftover `index.lock`, crashed persistent MCP servers restart with single-line timeouts, and `send_reasoning` reaches new sessions.
- 🔒 **API keys stay with their service**: a session with its own `api_base` (a gateway, proxy or local server) no longer falls back to `OPENAI_API_KEY` / `ANTHROPIC_API_KEY` and leaks a key to an address it was not issued for.
- Fixes after the v0.1.5 tag: Chat requests stay valid after transcript edits; streams carrying only keep-alives time out; headless mode reads `workdir` from `config.json`; a stopped turn is tidied while the session lock is held.

**Windows port** (found by real runtime testing)

- Fixed `freehand doctor` crashing on `os.getuid()` — introduced by 0.1.5's private-home check without a Windows guard.
- Fixed status symbols `✗` / `✓` raising `UnicodeEncodeError` on the default cp1252 console; the shim now forces stdout/stderr to UTF-8.
- Added a **pre-release smoke test**: CI runs `--version`, `--help`, `doctor` and `status` on native Windows and aborts the Release on any traceback or non-zero exit, so a broken build can never ship.

### v0.1.4 — upstream `114545c`

- Upstream: web token security fix, new `freehand acp` (Agent Client Protocol v1), bundled CLI now starts the MCP worker, plus Copilot login, model-list User-Agent, parallel tool results, undo/rewind, image previews and math rendering fixes.
- This repo: first minimal Windows adaptation (`_win.py` shim, removed the `win32` hard block, `.` as the default workdir, Electron looks for `freehand.exe`, NSIS + zip build targets) and first GitHub Actions auto-build.

### v0.1.3 — first Windows build

- First unofficial Windows x64 CLI / portable zip / NSIS installer, built from upstream 0.1.3 (sandbox Wine cross-compile).

## Citation

If Freehand helps your research, please cite the [upstream paper](https://arxiv.org/abs/2612.02442):

```bibtex
@article{zeng2026freehand,
  title  = {Freehand: The Bitter Lesson Comes to Agent Harnesses},
  author = {Zeng, Zezi and Zhao, Yuke and Tian, Muzhao and Yang, Yifan and Dai, Qi and Liu, Bei and Qiu, Kai
            and Zhao, Xinyi and Tian, Yurun and Li, Ji and Zhuang, Bohan and Zhu, Jihua and Luo, Chong},
  journal = {arXiv preprint arXiv:2612.02442},
  year   = {2026}
}
```

## Trademarks

This is an unofficial port, not affiliated with or endorsed by Microsoft, OpenAI, Anthropic or Google. References to ChatGPT, Codex, Claude and Gemini are for compatibility only. The trademark notice in the [upstream English README](https://github.com/microsoft/FreeHand/blob/main/README.md#trademarks) governs.

## Disclaimer

This is an unofficial community port, provided without warranty. Not recommended for production use. Use at your own risk.

## License

MIT — same as upstream. See [LICENSE](LICENSE).
