## Freehand 0.1.5 Preview — Windows x64（非官方移植）

基于 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) `v0.1.5 Preview`（上游 commit [`c6cf586`](https://github.com/microsoft/FreeHand/commit/c6cf586ae2cf9819b6ac9084a6e5b9c9339fef23)）编译的 **Windows x64 原生版本**。由 GitHub Actions 在 `windows-latest` 上原生构建，不是 Wine 交叉编译。

> ⚠️ 这是**非官方移植**。上游官方仅支持 macOS / Linux，Windows 支持由本仓库提供。

### 下载

| 文件 | 说明 | 大小 | SHA-256 |
|---|---|---|---|
| [`Freehand-0.1.5-win-x64.exe`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/Freehand-0.1.5-win-x64.exe) | NSIS 安装包 | 140 MiB | `ab645cdee82c7047285de09ae8360438117fdec1a104c8c3277b1825b07f17bd` |
| [`Freehand-0.1.5-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/Freehand-0.1.5-win-x64.zip) | 便携版，解压即用 | 174 MiB | `62a6c58fc82b1cf2acb1cc3f84e15381bc5eaee14116dacc7fe02f86f79020ff` |
| [`Freehand-CLI-0.1.5-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/Freehand-CLI-0.1.5-win-x64.zip) | 独立命令行版 | 26 MiB | `61bfb21a5fd3a2a73d8f294ebc61a560ca99832a2b8bcb624cfb685b68886f22` |
| [`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/SHA256SUMS.txt) | 校验清单 | 286 B | — |

### v0.1.5 主要变化

- **终端控制序列加固**：终端界面在显示模型回复、推理、命令及其输出前移除控制序列。此前文件、`cat` 打印的内容、网页或回复本身可能清屏、覆盖界面或改写剪贴板——上游建议所有终端用户升级。
- **私有家目录**：`~/.freehand`（或 `FREEHAND_HOME`）以 0700 权限创建，旧版本遗留的宽松权限目录首次使用时自动收紧。此前会话与日志是明文，同机其他账户可读。
- **兜底摘要**：关闭自动摘要后，仅在上下文即将装不下（或服务报告溢出）时做一次摘要，而不是以 *context full* 结束；自己管理上下文的模型不会触发。
- **修复**：终端鼠标复制保留原文；不区分大小写的驱动器上撤销仅改大小写的重命名；残留 `index.lock` 不再永久关闭 `/undo`；崩溃的持久化 MCP 服务下次调用重启，超时改为单行错误；`send_reasoning` 配置对新会话生效。
- **API key 只发给对应服务**（v0.1.5 tag 之后）：自带 `api_base` 的会话（网关、代理或本地服务）不再回退到 `OPENAI_API_KEY` / `ANTHROPIC_API_KEY`，避免密钥泄漏到非签发地址。
- **其他后续修复**：编辑会话记录后 Chat 请求仍有效；只有 keep-alive 的流会超时；headless 模式从 `config.json` 读取 `workdir`；停止的回合在会话锁内清理。

### Windows 移植做了什么

最小改动适配，共 6 个文件（+73 / −13），由幂等脚本 `scripts/apply_windows_patch.py` 应用（在 0.1.5 源码上 8 个锚点全部命中，二次运行全部 skip）：

- 新增 `src/freehand/_win.py`：补齐 `SIGKILL/SIGHUP/SIGWINCH`，用 `taskkill /F /T` 实现 `os.killpg`
- `cli.py`：解除 `win32` 硬拦截，缺少 `bash` 时告警而不是直接退出
- `runtime/agent.py`：Windows 默认工作目录用 `.` 而非 `/app`（上游 0.1.5 对 agent.py 的改动在 `compact_context` / `run_turn`，与本改动不重叠）
- `desktop/main.js`、`desktop/package.json`：内置 CLI 查找 `freehand.exe`，新增 NSIS + zip 构建目标

### 快速开始

1. 安装 [Git for Windows](https://git-scm.com/download/win)（或 WSL），确保 `where bash` 能找到 `bash`。agent 的工具调用依赖它；只聊天不执行命令可以跳过。
2. 双击 `Freehand-0.1.5-win-x64.exe` 安装，或解压便携版 zip 后运行 `Freehand.exe`。
3. 首次启动可选择语言，界面支持**简体中文**，登录模型服务商即可使用。
4. 独立 CLI：运行 `freehand.exe --help` 查看全部子命令。

### 校验

```powershell
Get-FileHash .\Freehand-0.1.5-win-x64.zip -Algorithm SHA256
# 期望: 62a6c58fc82b1cf2acb1cc3f84e15381bc5eaee14116dacc7fe02f86f79020ff
```

### 已知限制

- **未签名**：SmartScreen 会提示，请选择「更多信息 → 仍要运行」。
- **需要 bash**：没有 Git for Windows / WSL 时，agent 能聊天但不能执行命令。
- **集成终端面板**：Windows 上不可用（依赖 `pty`，上游自带判断）。
- **非官方版本**：问题请先在本仓库反馈，不要提交到上游 issue。

### 自动构建

本仓库的 GitHub Actions 每 6 小时轮询上游，发现新 commit 会自动同步源码、在 `windows-latest` 重新构建并刷新本 Release 的资产。发布前会对打包后的 CLI 运行冒烟测试（`--version`、`--help`、`doctor`、`status`），一旦出现 Python traceback 即中止发布，避免坏包上线。

### 相关链接

- [README（简体中文）](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.zh-CN.md)
- [README（English）](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.md)
- [Windows 构建说明](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/Freehand-0.1.5-Windows-%E6%9E%84%E5%BB%BA%E8%AF%B4%E6%98%8E.md)
- [上游 v0.1.5 发布说明](https://github.com/microsoft/FreeHand/blob/v0.1.5/docs/releases/0.1.5.md)

---

<details>
<summary>🇬🇧 English</summary>

## Freehand 0.1.5 Preview — Windows x64 (Unofficial Port)

A native **Windows x64** build compiled from [microsoft/FreeHand](https://github.com/microsoft/FreeHand) `v0.1.5 Preview` (upstream commit [`c6cf586`](https://github.com/microsoft/FreeHand/commit/c6cf586ae2cf9819b6ac9084a6e5b9c9339fef23)). Built natively on `windows-latest` with GitHub Actions — not cross-compiled with Wine.

> ⚠️ This is an **unofficial port**. Upstream officially supports only macOS / Linux; Windows support is provided by this repository.

### Downloads

| File | Description | Size | SHA-256 |
|---|---|---|---|
| [`Freehand-0.1.5-win-x64.exe`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/Freehand-0.1.5-win-x64.exe) | NSIS installer | 140 MiB | `ab645cdee82c7047285de09ae8360438117fdec1a104c8c3277b1825b07f17bd` |
| [`Freehand-0.1.5-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/Freehand-0.1.5-win-x64.zip) | Portable build, unzip and run | 174 MiB | `62a6c58fc82b1cf2acb1cc3f84e15381bc5eaee14116dacc7fe02f86f79020ff` |
| [`Freehand-CLI-0.1.5-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/Freehand-CLI-0.1.5-win-x64.zip) | Standalone CLI only | 26 MiB | `61bfb21a5fd3a2a73d8f294ebc61a560ca99832a2b8bcb624cfb685b68886f22` |
| [`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.5/SHA256SUMS.txt) | Checksum manifest | 286 B | — |

### What's new in v0.1.5

- **Terminal control sequences**: the terminal interface strips control sequences from model replies, reasoning, commands and command output before display. Written raw, a file printed by `cat`, a page the model read, or the reply itself could clear the screen, overdraw the interface or set the clipboard — upstream recommends all terminal users upgrade.
- **Private home directory**: `~/.freehand` (or `FREEHAND_HOME`) is created with mode 0700, and a directory left open by an earlier version is tightened on first use. Sessions and logs were plain text readable by other local accounts.
- **Last-resort summary**: with automatic summaries off, Freehand summarizes once only when the context would no longer fit (or the service reports overflow), instead of ending the turn as *context full*. Models that manage their own context never reach it.
- **Fixes**: mouse copy preserves text as written; undo of a case-only rename on case-insensitive drives; a leftover `index.lock` no longer disables `/undo`; a crashed persistent MCP server restarts on the next call and timeouts are single-line errors; `send_reasoning` reaches new sessions.
- **API keys stay with their service** (post-tag): a session with its own `api_base` (gateway, proxy, local server) no longer falls back to `OPENAI_API_KEY` / `ANTHROPIC_API_KEY` and leaks a key to an address it was not issued for.
- **Other follow-up fixes**: Chat requests stay valid after transcript edits; streams carrying only keep-alives time out; headless mode reads `workdir` from `config.json`; a stopped turn is tidied while the session lock is held.

### What the Windows port changes

A minimal adaptation: 6 files (+73 / −13), applied by the idempotent `scripts/apply_windows_patch.py` (all 8 anchors matched on 0.1.5 source; a second run skips everything):

- Added `src/freehand/_win.py`: restores `SIGKILL/SIGHUP/SIGWINCH` and implements `os.killpg` via `taskkill /F /T`
- `cli.py`: removed the `win32` hard block; warns instead of exiting when `bash` is missing
- `runtime/agent.py`: uses `.` rather than `/app` as the default Windows working directory (upstream's 0.1.5 edits to agent.py are in `compact_context` / `run_turn`, no overlap)
- `desktop/main.js` and `desktop/package.json`: look for the bundled `freehand.exe` and add NSIS + zip build targets

### Quick start

1. Install [Git for Windows](https://git-scm.com/download/win) (or WSL) and make sure `where bash` resolves. The agent's tool calls depend on it; chat-only use can skip this.
2. Run `Freehand-0.1.5-win-x64.exe` to install, or unzip the portable build and run `Freehand.exe`.
3. Choose your language on first launch — the interface supports **Simplified Chinese**. Sign in to a model provider and you are ready.
4. Standalone CLI: run `freehand.exe --help` for all subcommands.

### Verify

```powershell
Get-FileHash .\Freehand-0.1.5-win-x64.zip -Algorithm SHA256
# expected: 62a6c58fc82b1cf2acb1cc3f84e15381bc5eaee14116dacc7fe02f86f79020ff
```

### Known limitations

- **Unsigned**: SmartScreen will warn — choose "More info → Run anyway".
- **bash required**: without Git for Windows / WSL the agent can chat but cannot run commands.
- **Integrated terminal panel**: unavailable on Windows (depends on `pty`, disabled upstream).
- **Unofficial build**: please report issues here, not in the upstream tracker.

### Automatic builds

GitHub Actions polls upstream every 6 hours. When a new commit appears, it syncs the source, rebuilds on `windows-latest`, and refreshes this Release's assets. Before publishing, the packaged CLI is smoke-tested on native Windows (`--version`, `--help`, `doctor`, `status`); any Python traceback aborts the release so a broken build never ships.

### Related links

- [README (简体中文)](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.zh-CN.md)
- [README (English)](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.md)
- [Windows build notes](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/Freehand-0.1.5-Windows-%E6%9E%84%E5%BB%BA%E8%AF%B4%E6%98%8E.md)
- [Upstream v0.1.5 release notes](https://github.com/microsoft/FreeHand/blob/v0.1.5/docs/releases/0.1.5.md)

</details>
