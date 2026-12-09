# Freehand 0.1.4 Preview — 非官方 Windows x64 移植版

从 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) 源码 `114545c`（v0.1.4 Preview，2026-12-08）编译。上游官方只支持 macOS/Linux，源码对 `win32` 是硬拦截的，所以这是**最小改动的非官方移植**，不是官方 Windows 版。

## 交付物

| 文件 | 大小 | SHA-256 |
|---|---|---|
| `Freehand-0.1.4-win-x64.exe` | 139 MB | `716779eb5ceba7e97f8ac1061be000f550035128bd5fea6c606b54cdf71f1482` |
| `Freehand-0.1.4-win-x64.zip` | 173 MB | `7202e0b9c8d1c19389ddc35646b4f3187c5ed47a930ed1245476f38dc4e3e536` |
| `Freehand-CLI-0.1.4-win-x64.zip` | 26 MB | `4d4367564013dd187926b73498a9a66220de12f633d8a440a348cade7e05816e` |
| `freehand-windows-014.patch` | 7 KB | `a7b967b12975bec9cce1f7054c2952b60432882146c2d83ebe374844105f3e52` |

## v0.1.4 相对 v0.1.3 的变化

上游是一个安全更新 + 新功能版本（18 个 commit，详见 [release notes](https://github.com/microsoft/FreeHand/blob/main/docs/releases/0.1.4.md)）：

- **安全修复**：`freehand web` 的 token 不再放在 cookie（同机其他端口服务可能拿到 token），改为页面存储 + header 传递；`doctor` 隐藏代理密码。
- **ACP 会话**：`freehand acp` 支持 Agent Client Protocol v1，编辑器里可直接跑 Freehand；桌面端 bundled CLI 现在能正确启动 MCP worker。
- **其他修复**：Copilot 登录、模型列表 User-Agent、并行工具结果、undo/rewind、浏览器图片预览、数学渲染等。
- 打包侧：新增 `freehand.acp_mcp` 入口（`__acp_mcp__`），PyInstaller 打包已补上对应 hidden import。

## 构建方式

- **CLI**：Wine 里装 Windows CPython 3.12.10 + 依赖，PyInstaller 6.22.3 `--onedir` 打包（含 `terminal_child`、`acp_mcp`、`__main__` hidden imports）。产物 `freehand.exe` 为 PE32+ x64。
- **桌面端**：`electron-builder --win nsis zip --x64`，Electron 45.3.4，二进制走 npmmirror，不签名。
- **Wine 坑**：PyInstaller 的输出重定向到文件会触发 `OSError: [WinError 6] Invalid handle`，必须用管道；electron-builder 调 wine 生成卸载程序时需要 64 位 wine wrapper（`/usr/local/bin/wine` 指向 `/usr/lib/wine/wine64`）。

## Windows 改动（6 个文件，+73 / −13）

| 文件 | 改动 |
|---|---|
| `src/freehand/_win.py`（新增） | 补 `SIGKILL/SIGHUP/SIGWINCH`，`os.killpg` 用 `taskkill /F /T` 杀进程树 |
| `src/freehand/__init__.py` | 导入并调用 `_win.install()` |
| `src/freehand/cli.py` | 解除 `win32` 硬拦截，改为缺 bash 时告警 |
| `src/freehand/runtime/agent.py` | `workdir` 默认值 Windows 用 `.` 而非 `/app` |
| `desktop/main.js` | 内置 CLI 路径加 `.exe`，安装提示改 pip |
| `desktop/package.json` | 补 `build.win`（NSIS + zip，x64） |

## 验证结果

| 项目 | 结果 |
|---|---|
| `freehand.exe --version` | ✅ `freehand 0.1.4` |
| `freehand.exe --help` | ✅ 正常显示，`acp` 子命令已包含 |
| `freehand.exe web --port 8766 --no-open` | ✅ 服务启动，`Freehand 0.1.4 is at http://127.0.0.1:8766/?token=...`，缺 bash 时给出告警 |
| 便携版 zip | ✅ 解压即用的完整目录，含 `Freehand.exe`、`resources/app.asar`、`resources/freehand/freehand.exe` |
| NSIS 安装包 | ✅ 139 MB，载荷 `app-64.7z` 完整（2885 文件 / 430 MB，含卸载程序），7z 校验通过 |
| asar 内容 | ✅ 版本 `0.1.4`，包含 `.exe` 路径补丁 |
| 独立 CLI 包 | ✅ 解压后 `freehand.exe --version` = 0.1.4 |
| 未验证 | ⚠️ Electron 窗口在 Wine 下无法建窗（`DCompositionCreateDevice3 failed`），界面渲染/字体需在真机确认；NSIS 安装器在 Wine 下因「应用正在运行」检测无法走完落盘 |

## 使用前必做

1. 装 [Git for Windows](https://git-scm.com/download/win)（或 WSL），确保 `where bash` 能找到——agent 的 bash 工具依赖它，否则能聊天不能执行命令。
2. 包未签名，SmartScreen 首次拦截时点「更多信息 → 仍要运行」。
3. 集成终端面板在 Windows 上不可用（依赖 `pty`，上游自带判断）。
