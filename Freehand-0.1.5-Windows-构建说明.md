# Freehand 0.1.5 Preview — 非官方 Windows x64 移植版

从 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) 源码 `50ffa8842478ff61982d1b2b543fe8486412566c`（v0.1.5 Preview，2026-12-09）编译。上游官方只支持 macOS / Linux，源码对 `win32` 是硬拦截的，所以这是**最小改动的非官方移植**，不是官方 Windows 版。

> 实际交付物由 GitHub Actions 在 `windows-latest` 上原生构建，不是 Wine 交叉编译。校验和以每个 Release 自带的 [`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/latest/download/SHA256SUMS.txt) 为准。

## 交付物

| 文件 | 说明 |
|---|---|
| `Freehand-0.1.5-win-x64.exe` | NSIS 安装包，装到 `%LOCALAPPDATA%\Programs\Freehand`，带卸载程序 |
| `Freehand-0.1.5-win-x64.zip` | 便携版，解压即用 |
| `Freehand-CLI-0.1.5-win-x64.zip` | 独立命令行版 `freehand.exe` |
| `SHA256SUMS.txt` | 上述三个文件的官方校验和 |

大小与 SHA-256 请查对应 Release 的 `SHA256SUMS.txt`，不要在文档里硬编码——自动构建每次刷新产物，哈希会变。

## v0.1.5 相对 v0.1.4 的变化

上游是一个安全与可靠性更新（11 个 commit，详见 [release notes](https://github.com/microsoft/FreeHand/blob/v0.1.5/docs/releases/0.1.5.md)）：

- **终端控制序列**：终端界面在显示模型回复、推理、命令与命令输出前会移除控制序列。此前写进文件再由 `cat` 打印的内容、模型读到的网页或回复本身都可能清屏、覆盖界面或改写剪贴板。上游建议所有终端用户升级。
- **私有家目录**：`~/.freehand`（或 `FREEHAND_HOME`）以 0700 权限创建，旧版本留下的宽松权限目录首次使用时会自动收紧。此前的会话与日志是明文，同机其他账户可读。
- **兜底摘要**：关闭自动摘要后，只有在上下文即将装不下（或服务报告溢出）时才会做一次摘要，而不是直接以 *context full* 结束回合；自己管理上下文的模型不会触发。
- **修复**：终端鼠标复制保留原文；不区分大小写的驱动器上撤销仅改大小写的重命名；残留 `index.lock` 不再永久关闭 `/undo`；崩溃的持久化 MCP 服务下次调用会重启，超时改为单行错误；`send_reasoning` 配置生效。

## 构建方式

- **CLI**：GitHub Actions `windows-latest` + Python 3.12，PyInstaller `--onedir` 打包（含 `terminal_child`、`acp_mcp`、`__main__` hidden imports），产物 `freehand.exe` 为 PE32+ x64。
- **桌面端**：`electron-builder --win nsis zip --x64`，不签名。
- **自动化**：`.github/workflows/build-windows.yml` 每 6 小时轮询上游 `main`，发现新 commit 即同步 `upstream/`、重新构建并刷新 Release；也可 `workflow_dispatch` 手动触发。工作流用 `git ls-remote` 取精确 SHA，再按该 SHA clone 上游，避免 checkout 落后一个 commit 的竞态。

## Windows 改动（6 个文件，+73 / −13）

由 `scripts/apply_windows_patch.py` 幂等应用，基于字符串锚点而非行号，可跨上游常规变更；在 0.1.5 源码上 8 个锚点全部干净命中，二次运行全部 skip。

| 文件 | 改动 |
|---|---|
| `src/freehand/_win.py`（新增） | 补 `SIGKILL/SIGHUP/SIGWINCH`，`os.killpg` 用 `taskkill /F /T` 杀进程树 |
| `src/freehand/__init__.py` | 导入并调用 `_win.install()` |
| `src/freehand/cli.py` | 解除 `win32` 硬拦截，改为缺 bash 时告警 |
| `src/freehand/runtime/agent.py` | `workdir` 默认值 Windows 用 `.` 而非 `/app` |
| `desktop/main.js` | 内置 CLI 路径加 `.exe`，安装提示改 pip |
| `desktop/package.json` | 补 `build.win`（NSIS + zip，x64） |

上游 0.1.5 对 `agent.py` 的改动集中在 `compact_context` / `run_turn`（上下文兜底摘要），与我们的 `workdir` 改动位于不同位置，无冲突。

## 使用前必做

1. 装 [Git for Windows](https://git-scm.com/download/win)（或 WSL），确保 `where bash` 能找到——agent 的 bash 工具依赖它，否则能聊天不能执行命令。
2. 包未签名，SmartScreen 首次拦截时点「更多信息 → 仍要运行」。
3. 集成终端面板在 Windows 上不可用（依赖 `pty`，上游自带判断）。
