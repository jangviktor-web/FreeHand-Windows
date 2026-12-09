<p align="center">
  <img src="docs/assets/freehand-web.png" alt="Freehand. Give the model a freehand!" width="720">
</p>

<p align="center">
  <a href="https://github.com/jangviktor-web/FreeHand-Windows/releases"><img alt="Release" src="https://img.shields.io/badge/release-v0.1.4-FF8A2A?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/microsoft/FreeHand"><img alt="Upstream" src="https://img.shields.io/badge/upstream-microsoft%2FFreeHand-0E9FD8?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/jangviktor-web/FreeHand-Windows/blob/main/LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-3A78FF?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/jangviktor-web/FreeHand-Windows"><img alt="Platform: Windows x64" src="https://img.shields.io/badge/platform-Windows%20x64-0078D4?style=for-the-badge&logo=windows&logoColor=white&labelColor=0B0B0C"></a>
  <a href="README.md"><img alt="English" src="https://img.shields.io/badge/English-支持-3A78FF?style=for-the-badge&labelColor=0B0B0C"></a>
</p>

<p align="center"><a href="README.md">English</a> · <b>简体中文</b></p>

# Freehand for Windows（非官方移植版）

> 🪟 **[microsoft/FreeHand](https://github.com/microsoft/FreeHand) 的非官方 Windows x64 移植**。上游官方只支持 macOS / Linux，源码对 `win32` 硬拦截。本仓库通过最小改动补丁 + Wine 交叉编译 CLI，产出原生 Windows 程序。与 Microsoft 无关联，也未获其背书。

**一个把决策权交给模型的 agent harness。**

Freehand 给前沿模型约 200 字的运行时描述、一个 `bash` 工具，以及对自身上下文的完全控制。本版本把它带到 Windows：原生 `freehand.exe` 命令行 + Electron 桌面应用，**界面支持简体中文**。

[快速开始](#快速开始) · [功能截图](#功能截图) · [English](README.md) · [上游文档](https://github.com/microsoft/FreeHand#readme) · [Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases)

> ⚠️ **Alpha 版。Freehand 没有沙箱：** 模型命令以你的权限直接运行，不会二次确认。不信任的代码请在容器或虚拟机里跑，并阅读[上游安全说明](https://github.com/microsoft/FreeHand/blob/main/docs/security.md)。本仓库的 Windows 包**未签名**，SmartScreen 会提示，请点「更多信息 → 仍要运行」。

## 功能截图

**Web 界面** —— Windows 原生运行内置 CLI 的 `freehand web`：

<p align="center">
  <img src="docs/assets/freehand-web.png" width="900" alt="Windows 上的 Freehand web 界面：深色主题，左侧会话列表与项目列表，中间服务选择（ChatGPT、OpenAI、Anthropic、更多服务）和输入框。">
  <br>
  <sub>Windows 构建版本地提供 web UI，打开终端打印的一次性 URL 即可访问。</sub>
</p>

**命令行** —— PowerShell 中的 `freehand.exe --help`：

<p align="center">
  <img src="docs/assets/freehand-cli.png" width="900" alt="PowerShell 窗口显示 freehand.exe --help，包含子命令：login、logout、status、models、sessions、trace、skills、mcp、acp、web、stats、doctor、gc、update、check。">
  <br>
  <sub>原生 PE32+ x64 CLI，上游全部子命令均可用。</sub>
</p>

## 最新动态

- **[2026.12]** 基于上游 `114545c` 构建 **v0.1.4 Preview** —— 安全更新 + ACP 会话。
- **[2026.12]** 新增原生 Windows x64 构建（NSIS 安装包、便携 zip、独立 CLI）。

## 安装

从 [GitHub Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases) 下载，无需管理员权限，全部绿色可用。

| 文件 | 大小 | 说明 |
|---|---|---|
| `Freehand-0.1.4-win-x64.exe` | 139 MB | NSIS 安装包 → `%LOCALAPPDATA%\Programs\Freehand`，带卸载程序 |
| `Freehand-0.1.4-win-x64.zip` | 173 MB | 便携版，解压后运行 `Freehand.exe` |
| `Freehand-CLI-0.1.4-win-x64.zip` | 26 MB | 纯命令行版 —— `freehand.exe` + `_internal\` |

用 SHA-256 校验。权威校验和随每次 Release 一起发布，见
[`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/latest/download/SHA256SUMS.txt)
（每次自动构建都会重新生成）：

```powershell
Get-FileHash .\Freehand-0.1.4-win-x64.zip -Algorithm SHA256
# 结果与同一 Release 中的 SHA256SUMS.txt 对照即可。
```

> **需要 Git for Windows** 来提供 agent 命令依赖的 `bash`。安装 [Git for Windows](https://git-scm.com/download/win) 并确认 `where bash` 能找到。没有它也能聊天，但模型无法执行命令。

## 快速开始

### 终端

解压 `Freehand-CLI-0.1.4-win-x64.zip`，保持整个 `freehand\` 目录完整（PyInstaller onedir 结构，`freehand.exe` 与 `_internal\` 不能分开）：

```powershell
cd path\to\freehand
.\freehand.exe login            # 使用 ChatGPT（Plus/Pro）登录；或 login openai | anthropic
cd your\project
.\freehand.exe                  # 在当前目录开启交互会话
.\freehand.exe -c               # 继续本目录最近的会话
.\freehand.exe -p "fix the failing test"   # 无界面运行，stdout 输出总结
.\freehand.exe web              # 在浏览器中打开同样的会话
```

### 桌面应用（beta）

解压 `Freehand-0.1.4-win-x64.zip`，双击 `Freehand.exe`。因为未签名，SmartScreen 会提示，请选「更多信息 → 仍要运行」。桌面应用把文件、改动、Git 和终端放在对话旁边，并与 CLI 共享会话和设置。

### 中文界面

首次启动时选择**简体中文**，或在设置中切换语言。功能与英文版完全一致。

## 0.1.4 更新内容

- **安全修复**：`freehand web` 不再把 token 放在 cookie（同机其他端口可读取），改为页面本地存储 + header 传递；`doctor` 隐藏代理密码。
- **ACP 会话**：`freehand acp` 支持 Agent Client Protocol v1，编辑器可直接驱动 Freehand。
- 桌面端内置 CLI 现在能正确启动 MCP worker；另修复 Copilot 登录、模型列表 User-Agent、并行工具结果、undo/rewind、图片预览和数学渲染。

## 从源码构建

见 [Freehand-0.1.4-Windows-构建说明.md](Freehand-0.1.4-Windows-构建说明.md)。全部 Windows 适配改动见 [freehand-windows.patch](freehand-windows.patch)。

[自动化工作流](.github/workflows/build-windows.yml) 在 GitHub 的 `windows-latest` 上**原生编译**，无需 Wine：CLI 用 PyInstaller `--onedir`，桌面外壳用 `electron-builder --win nsis zip --x64`。本地复现：先运行 `python scripts/apply_windows_patch.py upstream`，再运行 `powershell -File scripts/build-windows.ps1 -Source upstream -Out dist`。

## 自动更新

Windows 构建会与上游自动保持同步：

- [`upstream/`](upstream/) 是 microsoft/FreeHand `main` 分支的纯净镜像，精确 commit 记录在 [`.upstream-commit`](upstream/.upstream-commit)。
- 定时 GitHub Actions 工作流每 6 小时轮询上游。检测到新 commit 后，同步源码、应用[幂等 Windows 补丁](scripts/apply_windows_patch.py)、在 `windows-latest` 上重新编译，并发布/更新 [GitHub Release](https://github.com/jangviktor-web/FreeHand-Windows/releases)。
- 也可手动触发：**Actions → Auto-build Windows client → Run workflow**（可勾选强制重建）。

补丁基于字符串锚点而非行号，上游常规改动不会使其失效；万一锚点变化，工作流会明确报错，而不是静默产出坏包。

## 免责声明

本项目为**非官方社区移植**，不提供任何保证，不建议用于生产环境。上游项目版权归 Microsoft 所有，遵循其原许可证。使用风险自负。

## 许可证

MIT —— 与上游一致，见 [LICENSE](LICENSE)。
