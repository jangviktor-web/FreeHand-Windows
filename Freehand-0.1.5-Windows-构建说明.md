# Freehand 0.1.5 Preview — 非官方 Windows x64 移植版

从 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) 源码 `c6cf586ae2cf9819b6ac9084a6e5b9c9339fef23`（v0.1.5 Preview，2026-12-09）编译。上游官方只支持 macOS / Linux，源码对 `win32` 是硬拦截的，所以这是**最小改动的非官方移植**，不是官方 Windows 版。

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

上游在 v0.1.5 tag 之后又合入 6 个修复 commit（截至 `c6cf586`，详见 [release notes](https://github.com/microsoft/FreeHand/blob/v0.1.5/docs/releases/0.1.5.md)）：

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
| `src/freehand/_win.py`（新增） | 补 `SIGKILL/SIGHUP/SIGWINCH`、`os.getuid()` 占位、stdout/stderr 强制 UTF-8；`os.killpg` 用 `taskkill /F /T` 杀进程树 |
| `src/freehand/__init__.py` | 导入并调用 `_win.install()` |
| `src/freehand/cli.py` | 解除 `win32` 硬拦截，改为缺 bash 时告警 |
| `src/freehand/runtime/agent.py` | `workdir` 默认值 Windows 用 `.` 而非 `/app` |
| `desktop/main.js` | 内置 CLI 路径加 `.exe`，安装提示改 pip |
| `desktop/package.json` | 补 `build.win`（NSIS + zip，x64） |

上游 0.1.5 对 `agent.py` 的改动集中在 `compact_context` / `run_turn`（上下文兜底摘要），与我们的 `workdir` 改动位于不同位置，无冲突。

## 已知兼容坑与自动拦截（维护者必读）

上游每次发版都可能引入新的 Windows 不兼容调用，而**构建成功不等于能运行**。0.1.5 就是教训：PyInstaller 与 electron-builder 全部通过，但两个命令一跑就崩。

| 版本 | 现象 | 根因 | 规避 |
|---|---|---|---|
| 0.1.5 | `freehand doctor` 启动时 Python traceback，`AttributeError: module 'os' has no attribute 'getuid'` | 上游为私有家目录检查新增 `os.getuid()`，未做 Windows 判断（同项目 `mcp.py` 的同类代码却正确用了 `hasattr`） | `_win.install()` 补 `os.getuid()` 占位（返回 PID，使 POSIX owner 判断为 False，跳过 chmod） |
| 0.1.5 | 输出 `✗` / `✓` 时 `UnicodeEncodeError: 'charmap' codec can't encode character` | Windows 控制台默认 cp1252，无法输出状态符号 | `_win.install()` 将 stdout/stderr 重建为 UTF-8 |
| 2026-12-10 | 定时构建失败：`electron-builder` 下载 NSIS 资源报 `HTTP 504 Gateway Time-out`，`dist` 里只有 zip 没有 exe | electron-builder 在构建时从 GitHub/CDN 下载工具，偶发网关超时，非代码问题 | `scripts/build-windows.ps1` 对 electron-builder 做最多 3 次重试，每次前清空 `dist`，避免残留产物被误判为成功 |
| 2026-12-10 | 上述失败后源码已同步到新 commit，但 Release 资产仍是旧的；后续触发因「SHA 无变化」一直跳过，状态卡死 | sync 先于 build 推进 `.upstream-commit`，build 失败后没有回滚机制 | build 成功时上传 `BUILD-INFO.txt` 记录实际构建的 SHA；sync job 检测资产 SHA 落后即自动重建，无需 force |

**自动拦截**：`.github/workflows/build-windows.yml` 在构建后、发布前运行 `scripts/smoke-test.ps1`，在原生 Windows 上实际执行 `--version`、`--help`、`doctor`、`status`，检查退出码与 Python traceback。任何一步失败都会让 workflow 变红并**阻止上传 Release 资产**。以后上游再引入类似不兼容，会在 CI 阶段暴露，而不是等用户反馈。

**维护检查清单**（上游发新版时）：

1. 在干净源码副本上跑 `python scripts/apply_windows_patch.py <src>`，确认所有锚点干净命中；若报 `anchor not found`，说明上游改动了补丁位置，先修脚本再构建。
2. 再跑一次确认幂等（全部 skip）。
3. 重点检查上游是否新增 `os.getuid` / `fcntl` / `pwd` / `termios` / `signal.SIG*` 等 POSIX-only 调用，或输出非 ASCII 符号——这些是 shim 目前覆盖的范围，新调用要补进 `_win.py`。
4. 本地冒烟：`powershell -File scripts/smoke-test.ps1 -CliExe <src>/desktop/runtime/freehand/freehand.exe -ExpectedVersion <ver>`（沙箱 Wine 也能跑，但真 Windows 更准）。
5. 触发 Actions，确认 **Smoke test packaged CLI on native Windows** 步骤为绿色，再核对 Release 资产时间戳与 `SHA256SUMS.txt`。

## 使用前必做

1. 装 [Git for Windows](https://git-scm.com/download/win)（或 WSL），确保 `where bash` 能找到——agent 的 bash 工具依赖它，否则能聊天不能执行命令。
2. 包未签名，SmartScreen 首次拦截时点「更多信息 → 仍要运行」。
3. 集成终端面板在 Windows 上不可用（依赖 `pty`，上游自带判断）。
