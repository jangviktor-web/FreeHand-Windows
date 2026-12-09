# Freehand for Windows（非官方移植）

基于 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) 源码编译的 **Windows x64 客户端**。

> 上游官方仅支持 macOS / Linux，源码对 `win32` 硬拦截（提示用 WSL2）。本项目是**最小改动的非官方 Windows 移植**，不是官方发布版，也不隶属于 Microsoft。

## 当前版本

**v0.1.4 Preview** — 基于上游 commit `114545c`（2026-12-08，安全更新 + ACP 功能版）。

## 下载

大文件（>100 MB）放在 [Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases) 页面，源码改动以补丁形式放在本仓库。

| 文件 | 大小 | 说明 |
|---|---|---|
| `Freehand-0.1.4-win-x64.exe` | 139 MB | NSIS 安装包，装到 `%LOCALAPPDATA%\Programs\Freehand`，免管理员，带卸载程序 |
| `Freehand-0.1.4-win-x64.zip` | 173 MB | 便携版，解压即用 |
| `Freehand-CLI-0.1.4-win-x64.zip` | 26 MB | 纯命令行 `freehand.exe` |
| `freehand-windows-014.patch` | 7 KB | 全部 Windows 适配源码改动 |

校验和见 [SHA256SUMS.txt](SHA256SUMS.txt)。Windows 下校验：

```powershell
Get-FileHash .\Freehand-0.1.4-win-x64.exe -Algorithm SHA256
```

## 快速开始（便携版）

1. 解压 `Freehand-0.1.4-win-x64.zip` 到任意目录，双击 `Freehand.exe`。
2. 确认 `where bash` 能找到 Git Bash（装 [Git for Windows](https://git-scm.com/download/win)），否则能聊天、不能执行命令。
3. SmartScreen 提示时点「更多信息 → 仍要运行」（包未签名）。

CLI 版解压得到 `freehand\` 目录（含 `freehand.exe` 与 `_internal\`），**不能拆开**，在 PowerShell 中：

```powershell
.\freehand\freehand.exe --help
```

## v0.1.4 相对 v0.1.3 的变化

- **安全修复**：`freehand web` 的 token 不再放 cookie，改为页面本地存储 + header 传递；`doctor` 隐藏代理密码。
- **ACP 会话**：`freehand acp` 支持 Agent Client Protocol v1。
- 其他修复见 [上游 release notes](https://github.com/microsoft/FreeHand/blob/main/docs/releases/0.1.4.md)。

## 构建方法

见 [Freehand-0.1.4-Windows-构建说明.md](Freehand-0.1.4-Windows-构建说明.md)。要点：

- CLI：Wine 中装 Windows CPython 3.12.10，PyInstaller `--onedir` 打包成 `freehand.exe`。
- 桌面端：`electron-builder --win nsis zip --x64`，Electron 45.3.4，不签名。
- 所有源码改动共 6 个文件（+73 / −13），见补丁。

## 免责声明

本项目为非官方社区移植，不提供任何保证。**不建议用于生产环境**。使用前请自行评估风险。上游项目版权归 Microsoft 所有，遵循其原许可证。
