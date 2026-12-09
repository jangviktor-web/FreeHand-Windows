## Freehand 0.1.4 Preview — Windows x64（非官方移植）

基于 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) `v0.1.4 Preview`（上游 commit [`114545c`](https://github.com/microsoft/FreeHand/commit/114545c3dfeaaa4c89a002c44178c88658ffd7d1)）编译的 **Windows x64 原生版本**。由 GitHub Actions 在 `windows-latest` 上原生构建，不是 Wine 交叉编译。

> ⚠️ 这是**非官方移植**。上游官方仅支持 macOS / Linux，Windows 支持由本仓库提供。

### 下载

| 文件 | 说明 | 大小 | SHA-256 |
|---|---|---|---|
| [`Freehand-0.1.4-win-x64.exe`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/Freehand-0.1.4-win-x64.exe) | NSIS 安装包 | 140 MiB | `7b6c47d394c66f1297dea793113c781e5e2ce98167971cce5d6d9d75eca4f495` |
| [`Freehand-0.1.4-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/Freehand-0.1.4-win-x64.zip) | 便携版，解压即用 | 174 MiB | `9f5b282fd7c04ca8b5d4bcf6f01eda9496c1b06f389606cbb94977780e6ffcd9` |
| [`Freehand-CLI-0.1.4-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/Freehand-CLI-0.1.4-win-x64.zip) | 独立命令行版 | 26 MiB | `0833a7e02b9253f1ae860e7c9ce89e748a282248b9ddbdf376db38726c295ed6` |
| [`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/SHA256SUMS.txt) | 校验清单 | 286 B | — |

### v0.1.4 主要变化

- **安全修复**：`freehand web` 的 token 不再放进 cookie，改为页面存储 + header 传递；`freehand doctor` 隐藏代理密码。
- **ACP 会话**：新增 `freehand acp`，支持 Agent Client Protocol v1，可在编辑器中直接调用 Freehand。
- **桌面端**：bundled CLI 现在能正确启动 MCP worker。
- **其他修复**：Copilot 登录、模型列表 User-Agent、并行工具结果、undo/rewind、图片预览、数学渲染等。

### Windows 移植做了什么

最小改动适配，共 6 个文件（+73 / −13），补丁见 [`freehand-windows-014.patch`](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/freehand-windows-014.patch)：

- 新增 `src/freehand/_win.py`：补齐 `SIGKILL/SIGHUP/SIGWINCH`，用 `taskkill /F /T` 实现 `os.killpg`
- `cli.py`：解除 `win32` 硬拦截，缺少 `bash` 时告警而不是直接退出
- `runtime/agent.py`：Windows 默认工作目录用 `.` 而非 `/app`
- `desktop/main.js`、`desktop/package.json`：内置 CLI 查找 `freehand.exe`，新增 NSIS + zip 构建目标

### 快速开始

1. 安装 [Git for Windows](https://git-scm.com/download/win)（或 WSL），确保 `where bash` 能找到 `bash`。agent 的工具调用依赖它；只聊天不执行命令可以跳过。
2. 双击 `Freehand-0.1.4-win-x64.exe` 安装，或解压便携版 zip 后运行 `Freehand.exe`。
3. 首次启动可选择语言，界面支持**简体中文**，登录模型服务商即可使用。
4. 独立 CLI：运行 `freehand.exe --help` 查看全部子命令。

### 校验

下载后可用 PowerShell 核对：

```powershell
Get-FileHash .\Freehand-0.1.4-win-x64.zip -Algorithm SHA256
# 期望: 9f5b282fd7c04ca8b5d4bcf6f01eda9496c1b06f389606cbb94977780e6ffcd9
```

### 已知限制

- **未签名**：SmartScreen 会提示，请选择「更多信息 → 仍要运行」。
- **需要 bash**：没有 Git for Windows / WSL 时，agent 能聊天但不能执行命令。
- **集成终端面板**：Windows 上不可用（依赖 `pty`，上游自带判断）。
- **非官方版本**：问题请先在本仓库反馈，不要提交到上游 issue。

### 自动构建

本仓库的 GitHub Actions 每 6 小时轮询上游，发现新 commit 会自动同步源码、在 `windows-latest` 重新构建并刷新本 Release 的资产。

### 相关链接

- [README（简体中文）](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.zh-CN.md)
- [README（English）](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.md)
- [Windows 构建说明](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/Freehand-0.1.4-Windows-%E6%9E%84%E5%BB%BA%E8%AF%B4%E6%98%8E.md)
- [上游 v0.1.4 发布说明](https://github.com/microsoft/FreeHand/blob/main/docs/releases/0.1.4.md)

---

<details>
<summary>🇬🇧 English</summary>

## Freehand 0.1.4 Preview — Windows x64 (Unofficial Port)

A native **Windows x64** build compiled from [microsoft/FreeHand](https://github.com/microsoft/FreeHand) `v0.1.4 Preview` (upstream commit [`114545c`](https://github.com/microsoft/FreeHand/commit/114545c3dfeaaa4c89a002c44178c88658ffd7d1)). Built natively on `windows-latest` with GitHub Actions — not cross-compiled with Wine.

> ⚠️ This is an **unofficial port**. Upstream officially supports only macOS / Linux; Windows support is provided by this repository.

### Downloads

| File | Description | Size | SHA-256 |
|---|---|---|---|
| [`Freehand-0.1.4-win-x64.exe`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/Freehand-0.1.4-win-x64.exe) | NSIS installer | 140 MiB | `7b6c47d394c66f1297dea793113c781e5e2ce98167971cce5d6d9d75eca4f495` |
| [`Freehand-0.1.4-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/Freehand-0.1.4-win-x64.zip) | Portable build, unzip and run | 174 MiB | `9f5b282fd7c04ca8b5d4bcf6f01eda9496c1b06f389606cbb94977780e6ffcd9` |
| [`Freehand-CLI-0.1.4-win-x64.zip`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/Freehand-CLI-0.1.4-win-x64.zip) | Standalone CLI only | 26 MiB | `0833a7e02b9253f1ae860e7c9ce89e748a282248b9ddbdf376db38726c295ed6` |
| [`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/download/v0.1.4/SHA256SUMS.txt) | Checksum manifest | 286 B | — |

### What's new in v0.1.4

- **Security**: `freehand web` no longer puts its token in a cookie; it uses page storage + a header instead. `freehand doctor` now hides proxy passwords.
- **ACP sessions**: new `freehand acp` command implements Agent Client Protocol v1, so Freehand can run directly from an editor.
- **Desktop**: the bundled CLI now starts the MCP worker correctly.
- **Other fixes**: Copilot login, model-list User-Agent, parallel tool results, undo/rewind, image previews, math rendering, and more.

### What the Windows port changes

A minimal adaptation: 6 files (+73 / −13). See [`freehand-windows-014.patch`](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/freehand-windows-014.patch):

- Added `src/freehand/_win.py`: restores `SIGKILL/SIGHUP/SIGWINCH` and implements `os.killpg` via `taskkill /F /T`
- `cli.py`: removed the `win32` hard block; warns instead of exiting when `bash` is missing
- `runtime/agent.py`: uses `.` rather than `/app` as the default Windows working directory
- `desktop/main.js` and `desktop/package.json`: look for the bundled `freehand.exe` and add NSIS + zip build targets

### Quick start

1. Install [Git for Windows](https://git-scm.com/download/win) (or WSL) and make sure `where bash` resolves. The agent's tool calls depend on it; chat-only use can skip this.
2. Run `Freehand-0.1.4-win-x64.exe` to install, or unzip the portable build and run `Freehand.exe`.
3. Choose your language on first launch — the interface supports **Simplified Chinese**. Sign in to a model provider and you are ready.
4. Standalone CLI: run `freehand.exe --help` for all subcommands.

### Verify

Check the download in PowerShell:

```powershell
Get-FileHash .\Freehand-0.1.4-win-x64.zip -Algorithm SHA256
# expected: 9f5b282fd7c04ca8b5d4bcf6f01eda9496c1b06f389606cbb94977780e6ffcd9
```

### Known limitations

- **Unsigned**: SmartScreen will warn — choose "More info → Run anyway".
- **bash required**: without Git for Windows / WSL the agent can chat but cannot run commands.
- **Integrated terminal panel**: unavailable on Windows (depends on `pty`, disabled upstream).
- **Unofficial build**: please report issues here, not in the upstream tracker.

### Automatic builds

GitHub Actions polls upstream every 6 hours. When a new commit appears, it syncs the source, rebuilds on `windows-latest`, and refreshes this Release's assets.

### Related links

- [README (简体中文)](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.zh-CN.md)
- [README (English)](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/README.md)
- [Windows build notes](https://github.com/jangviktor-web/FreeHand-Windows/blob/main/Freehand-0.1.4-Windows-%E6%9E%84%E5%BB%BA%E8%AF%B4%E6%98%8E.md)
- [Upstream v0.1.4 release notes](https://github.com/microsoft/FreeHand/blob/main/docs/releases/0.1.4.md)

</details>
