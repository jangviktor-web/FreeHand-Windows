<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/readme-header-dark.svg?v=bold-2">
    <img src="docs/assets/readme-header-light.svg?v=bold-2" alt="Freehand：把决定权交给模型" width="640">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/jangviktor-web/FreeHand-Windows/releases"><img alt="Release" src="https://img.shields.io/badge/release-v0.1.5-FF8A2A?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/microsoft/FreeHand"><img alt="上游" src="https://img.shields.io/badge/upstream-microsoft%2FFreeHand-0E9FD8?style=for-the-badge&labelColor=0B0B0C"></a>
  <a href="https://github.com/jangviktor-web/FreeHand-Windows"><img alt="Windows x64" src="https://img.shields.io/badge/platform-Windows%20x64-0078D4?style=for-the-badge&logo=windows&logoColor=white&labelColor=0B0B0C"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-3A78FF?style=for-the-badge&labelColor=0B0B0C"></a>
</p>

<p align="center"><a href="README.md">English</a> · <b>简体中文</b></p>
<p align="center"><sub>本仓库是 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) 的非官方 Windows 移植；本文模仿上游中文 README 改写。</sub></p>

# Freehand for Windows x64 — microsoft/FreeHand 基于官方项目代码编译 Windows 版本

> 🪟 **基于官方项目代码编译 Windows 版本**：上游官方仅支持 macOS / Linux，并对 `win32` 硬拦截。本仓库用最小改动补丁 + 原生编译，产出可运行的 Windows 客户端。与 Microsoft 无关联，也未获其背书。

**一个把决定权交给模型的智能体运行框架（agent harness）。** Freehand for Windows 是 [microsoft/FreeHand](https://github.com/microsoft/FreeHand) 的非官方 Windows x64 原生移植版，提供 `freehand.exe` 命令行与 Electron 桌面应用，面向 AI 编程智能体。内置单个 `bash` 工具、MCP 与 ACP 会话支持、**简体中文界面**，兼容 DeepSeek、Claude、OpenAI 等前沿模型。

Freehand 只给前沿模型三样东西：一段约 200 词的运行环境说明、一个 `bash` 工具，并让它自己管理上下文。我们在
5 个基准、3 个模型家族上把它与 Codex、Claude Code、Gemini CLI、OpenCode、Pi 和 DeepSeek Harness 做了对比，在全部设置中
Freehand 得分最高、成本最低，平均耗时也最短（[结果](#结果)数据来自上游）。

这个 Windows 构建提供原生 `freehand.exe` 命令行和 Electron 桌面应用，**界面支持简体中文**，与终端版共用同一套会话与设置。

**请搭配前沿模型使用。** Freehand 把决定权交给模型，只有模型能做好这些决定时才划算：在弱模型上，传统的 Harness 依然更好（见[结果](#结果)）。

[快速开始](#快速开始) · [功能截图](#功能截图) · [理念](#理念) · [安全](#安全) · [自动更新](#自动更新) · [Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases) · [上游文档](https://github.com/microsoft/FreeHand#readme)

> Alpha 阶段。**Freehand 没有沙箱：** 模型执行的命令拥有你的全部权限，执行前不会询问。运行不可信代码时请使用容器或虚拟机，并阅读[安全模型](https://github.com/microsoft/FreeHand/blob/main/docs/security.md)。本仓库的 Windows 包**未签名**，SmartScreen 会提示，请选「更多信息 → 仍要运行」。

<p align="center">
  <img src="docs/assets/demo.gif" alt="Freehand 0.1.5 Windows 演示：简体中文界面、DeepSeek Hy4 与真实的 bash 工具调用。" width="900">
  <br>
  <sub>42 秒 Windows 真机演示 —— 简体中文界面、DeepSeek Hy4 与一次真实的 <code>bash</code> 工具调用。<a href="docs/assets/demo.mp4">下载原始 MP4（6.5 MB）</a></sub>
</p>

## 动态

- **[2026.12]** 🪟 新增原生 Windows x64 构建：NSIS 安装包、便携 zip、独立 CLI，并接入 GitHub Actions 自动跟随上游更新。
- **[2026.12]** 基于上游 `c6cf586` 构建 **v0.1.5 Preview** —— 服务商 API key 不再错发给其他地址，并修复会话记录编辑、停滞流与会话锁问题。
- **[2026.12]** 基于上游 `114545c` 构建 **v0.1.4 Preview** —— 安全更新 + ACP 会话。
- **[2026.12]** 📄 上游发布 [Freehand 论文](https://arxiv.org/abs/2612.02442)，并在 [PyPI](https://pypi.org/project/freehand-ai/) 开源 `freehand-ai`。
- 📜 完整版本历史见[更新日志](#更新日志)。

## 安装

支持平台：**Windows x64**（本仓库原生构建）。上游官方支持 macOS 和 Linux；WSL2 下也可运行上游的命令行与 Web 界面。

从 [GitHub Releases](https://github.com/jangviktor-web/FreeHand-Windows/releases) 下载，无需管理员权限，全部绿色可用：

| 文件 | 大小 | 说明 |
|---|---|---|
| `Freehand-0.1.5-win-x64.exe` | 139 MB | NSIS 安装包，装到 `%LOCALAPPDATA%\Programs\Freehand`，带卸载程序 |
| `Freehand-0.1.5-win-x64.zip` | 173 MB | 便携版，解压即用 |
| `Freehand-CLI-0.1.5-win-x64.zip` | 26 MB | 纯命令行版 `freehand.exe` |

用 SHA-256 校验。权威校验和随每次 Release 发布，见 [`SHA256SUMS.txt`](https://github.com/jangviktor-web/FreeHand-Windows/releases/latest/download/SHA256SUMS.txt)（每次自动构建都会重新生成）：

```powershell
Get-FileHash .\Freehand-0.1.5-win-x64.zip -Algorithm SHA256
# 结果与同一 Release 中的 SHA256SUMS.txt 对照即可。
```

> **需要 Git for Windows** 来提供 agent 命令依赖的 `bash`。安装 [Git for Windows](https://git-scm.com/download/win) 并确认 `where bash` 能找到。没有它也能聊天，但模型无法执行命令。

## 快速开始

### 终端

解压 `Freehand-CLI-0.1.5-win-x64.zip`，保持整个 `freehand\` 目录完整（PyInstaller onedir 结构，`freehand.exe` 与 `_internal\` 不能分开）：

```powershell
cd path\to\freehand
.\freehand.exe login            # 用 ChatGPT（Plus 或 Pro）登录；或使用 API key：login openai | anthropic
cd your\project
.\freehand.exe                  # 在当前目录开启交互会话
.\freehand.exe -c               # 继续这里的上一次会话
.\freehand.exe -p "fix the failing test"   # 无界面运行：过程输出到 stderr，总结输出到 stdout
.\freehand.exe web              # 在浏览器中打开同样的会话
```

全部命令、快捷键、斜杠命令和设置见[上游使用说明](https://github.com/microsoft/FreeHand/blob/main/docs/usage.md)（英文）。

### 桌面应用（Beta）

<p align="center">
  <img src="docs/assets/freehand-cli.png" width="900" alt="PowerShell 窗口显示 freehand.exe --help，含 login、status、models、sessions、mcp、acp、web、doctor 等子命令。">
  <br>
  <sub>原生 PE32+ x64 命令行，上游全部子命令均可用。</sub>
</p>

桌面应用是可选的：文件、改动、Git 和终端都在对话旁边，并且与终端版共用同一套会话和设置，在一边开始的会话可以在另一边继续。

解压 `Freehand-0.1.5-win-x64.zip`，双击 `Freehand.exe`。因为未签名，SmartScreen 会提示，请选「更多信息 → 仍要运行」。

登录可在应用内完成，或使用 `freehand.exe login`。更多说明见[上游桌面文档](https://github.com/microsoft/FreeHand/blob/main/desktop/README.md)（英文）。

### 简体中文界面

首次启动时选择**简体中文**，或在设置中切换语言。功能与英文版完全一致。以下是 Windows 版的真实中文界面截图：

<p align="center">
  <img src="docs/assets/zh-ui-chat.png" width="900" alt="Freehand Windows 中文主界面：新建会话、DeepSeek Hy4 模型选择与对话输入框。">
</p>

<p align="center">
  <img src="docs/assets/zh-ui-settings-general.png" width="900" alt="Freehand Windows 中文设置 - 通用：进度汇报、下一问建议、打开文件方式与通知。">
</p>

<p align="center">
  <img src="docs/assets/zh-ui-settings-about.png" width="900" alt="Freehand Windows 中文设置 - 关于：Freehand 0.1.5、文件位置与本机服务状态。">
</p>

## 功能截图

**Web 界面** —— Windows 原生运行内置 CLI 的 `freehand web`：

<p align="center">
  <img src="docs/assets/freehand-web.png" width="900" alt="Windows 上的 Freehand web 界面：深色主题，左侧会话列表与项目列表，中间服务选择（ChatGPT、OpenAI、Anthropic、更多服务）和输入框。">
</p>

**命令行** —— PowerShell 中的 `freehand.exe --help`：

<p align="center">
  <img src="docs/assets/freehand-cli.png" width="900" alt="PowerShell 窗口显示 freehand.exe --help 的全部子命令。">
</p>

## 理念

"苦涩的教训"（The Bitter Lesson）指出：人为写进 AI 系统的知识起初有用，最终会被通用方法超越。主流运行框架替模型做了大量决定：提示词规定如何着手任务，工具集和超时规定如何行动，阈值压缩决定记住什么，而这些都在模型看到任务之前就定好了。对较弱的模型，这些预设是"拐杖"；对前沿模型，它们变成了"牢笼"。Freehand 只遵循一条原则：**给模型一个 shell、它自己的记忆和一块计量表，其余一切由它自己决定。**

| 决定 | 常见框架 | Freehand |
|---|---|---|
| 怎样着手任务（策略） | 长系统提示词里的规则、工作流和提醒 | 纯描述性的运行说明，不立规则 |
| 用什么工具（执行） | 几十个预设工具 | 一个 `bash` 工具，模型按任务需要自己构造 |
| 命令执行多久（执行） | 固定的超时和轮询间隔 | 模型为每条命令设定超时，也可以把任务放到后台 |
| 上下文里留什么（记忆） | 到达固定阈值自动压缩 | 模型在运行时动态管理自己的上下文 |

自动压缩仍作为可选功能保留，默认关闭。面向模型的部分刻意保持这么小；面向人的部分则很完整：桌面应用（Beta）、浏览器界面（`freehand web`）和终端界面，支持流式 Markdown、随时中断、会话与恢复、逐轮撤销、切换模型、费用和上下文显示以及导出 HTML。

## 结果

以下数据来自上游，在 11 项设置中（五个基准，模型为 GPT-6-astra、Claude Opus 5.5 和 Gemini 4 Carbon），Freehand 每一项都取得了最高得分和最低成本，单任务平均耗时也最短。相较第一方框架，平均提分 5.1 个百分点、降本 45%。Windows 构建复用同一套运行时，行为一致。

| 基准 | 模型 | Freehand（得分 · 单任务成本） | 第一方框架（得分 · 单任务成本） |
|---|---|---|---|
| Terminal-Bench 4 | GPT-6-astra | **57.1%** · **$3.34** | Codex 54.6% · $6.13 |
| | Claude Opus 5.5 | **61.9%** · **$3.38** | Claude Code 54.9% · $4.91 |
| Terminal-Bench Science | GPT-6-astra | **63.8%** · **$8.54** | Codex 58.1% · $12.99 |
| Agents' Last Exam | GPT-6-astra | **67.5%** · **$2.06** | Codex 63.6% · $4.64 |
| OSWorld 2.1 | GPT-6-astra | **76.2%** · **$4.51** | Codex 68.3% · $15.33 |

换成较弱的模型，结果就反过来了。Freehand 面向前沿模型；用较小的模型时，该模型的第一方框架可能更合适。其他基线、消融实验和分析见[上游论文](https://arxiv.org/abs/2612.02442)。

## 模型与服务商

| 服务商 | 登录方式 |
|---|---|
| OpenAI（默认） | `freehand.exe login` 使用 ChatGPT Plus 或 Pro 订阅，或 `login openai` 使用 API key |
| Anthropic | `freehand.exe login anthropic`，然后 `--provider anthropic` |
| 任意兼容 OpenAI Chat Completions 的接口 | `--provider openai-chat --api-base <url> --api-key-env <VAR>` |
| LiteLLM 等网关，用一个 key 访问多个模型 | [上游网关文档](https://github.com/microsoft/FreeHand/blob/main/docs/gateway.md) |

在运行中的会话里用 `/model` 切换模型，服务商会随之切换。

## 安全

Freehand 是一个以你的权限运行的本地工具。它没有沙箱，也没有确认提示：边界由你在 Freehand 外面划定，边界之内一切由模型决定。

- 命令以你的身份运行，能访问你的文件、网络、凭据和环境变量。
- Windows 版的 agent 工具通过 `bash -lc` 执行，需要 Git for Windows 的 Git Bash 或 WSL 的 bash 在 `PATH` 中。
- 仓库内容属于不可信输入。`AGENTS.md` 和项目技能只在你信任过的文件夹中加载。
- 没有遥测。Freehand 只与你配置的模型服务和 MCP 服务器通信。
- 本仓库的二进制未签名，请从本仓库的 Releases 页面下载并核对 SHA-256。

完整的安全模型见[上游安全文档](https://github.com/microsoft/FreeHand/blob/main/docs/security.md)。漏洞报告见[上游 SECURITY.md](https://github.com/microsoft/FreeHand/blob/main/SECURITY.md)。

## 开发

上游源码镜像在 [`upstream/`](upstream/)，精确 commit 记录在其中。Windows 适配补丁为 [`freehand-windows.patch`](freehand-windows.patch)。

[自动化工作流](.github/workflows/build-windows.yml) 在 GitHub 的 `windows-latest` 上原生编译，无需 Wine：CLI 用 PyInstaller `--onedir`，桌面外壳用 `electron-builder --win nsis zip --x64`。本地复现：

```powershell
python scripts/apply_windows_patch.py upstream
powershell -File scripts/build-windows.ps1 -Source upstream -Out dist
powershell -File scripts/smoke-test.ps1 -CliExe upstream/desktop/runtime/freehand/freehand.exe -ExpectedVersion <版本>
```

发布前 CI 会对打包后的 CLI 跑[冒烟测试](scripts/smoke-test.ps1)（`--version`、`--help`、`doctor`、`status`），出现 Python traceback 或异常退出即中止发布。它防的是哪些 Windows 兼容坑，见[构建说明](Freehand-0.1.5-Windows-%E6%9E%84%E5%BB%BA%E8%AF%B4%E6%98%8E.md)。

## 🧭 关于上游

Freehand 属于微软研究院的 [AgentOpt 系列](https://microsoft.github.io/SkillOpt/agentopt/)，覆盖智能体系统的各个部分。本仓库仅移植其中的运行框架，上游项目版权归 Microsoft 所有，详见 [AgentOpt 系列主页](https://microsoft.github.io/SkillOpt/agentopt/)。

### 与 microsoft/FreeHand 的关联

本仓库是**独立仓库**，不是 GitHub fork —— GitHub 只在创建仓库时记录 fork 关系，已有的独立仓库无法事后转为 fork。但它在实际层面上与上游充分关联：

- **主页**指向 [microsoft/FreeHand](https://github.com/microsoft/FreeHand)，描述和 Topics 中也明确标注上游。
- **`upstream/`** 逐字镜像上游 `main`，精确 commit 记录在 [`upstream/.upstream-commit`](upstream/.upstream-commit)。
- **自动化**轮询上游，一旦上游更新就重建 Windows 二进制（见下节）。
- 手动跟踪上游可添加 remote 后对比：

  ```bash
  git remote add upstream https://github.com/microsoft/FreeHand.git
  git fetch upstream
  git diff HEAD..upstream/main -- upstream/
  ```

## 自动更新

- [`upstream/`](upstream/) 是 microsoft/FreeHand `main` 分支的纯净镜像。
- 定时 GitHub Actions 工作流每 6 小时轮询上游。检测到新 commit 后，同步源码、应用[幂等 Windows 补丁](scripts/apply_windows_patch.py)、在 `windows-latest` 上重新编译，并发布/更新 [GitHub Release](https://github.com/jangviktor-web/FreeHand-Windows/releases)。
- 也可手动触发：**Actions → Auto-build Windows client → Run workflow**（可勾选强制重建）。

## 参与贡献

欢迎提交 issue 和 PR，尤其是补丁锚点因上游改动失效时的修复，见本仓库 Issues。

## 更新日志

本仓库版本跟随上游并叠加最小 Windows 适配。下面只列与 Windows 包直接相关的变化；上游完整变更见 [CHANGELOG.md](https://github.com/microsoft/FreeHand/blob/main/CHANGELOG.md)。

### v0.1.5（当前）— 上游 `c6cf586`

**上游变化**

- 🔒 终端控制序列加固：模型回复、推理、命令及其输出在显示前剥离控制序列，被打印的文件或网页再也无法清屏、覆盖界面或改写剪贴板。
- 🔒 私有家目录：`~/.freehand`（或 `FREEHAND_HOME`）以 0700 创建，旧版本遗留的宽松权限目录首次使用时自动收紧。
- 兜底摘要：关闭自动摘要后，仅在上下文即将装不下时摘要一次，而不是以 *context full* 结束回合。
- 修复：终端鼠标复制保留原文、大小写重命名的撤销、残留 `index.lock`、崩溃的持久化 MCP 服务重启且超时改为单行错误、`send_reasoning` 对新会话生效。
- 🔒 **API key 只发给对应服务**：自带 `api_base` 的会话（网关、代理或本地服务）不再回退到 `OPENAI_API_KEY` / `ANTHROPIC_API_KEY`，避免密钥被发到非签发地址。
- v0.1.5 tag 之后的修复：编辑会话记录后 Chat 请求仍有效；只有 keep-alive 的流会超时；headless 模式从 `config.json` 读取 `workdir`；停止的回合在会话锁内清理。

**Windows 移植修复**（实测发现）

- 修复 `freehand doctor` 因 `os.getuid()` 在 Windows 不存在而崩溃——0.1.5 上游私有家目录检查引入，未做平台判断。
- 修复 `✗` / `✓` 状态符号在 Windows 默认 cp1252 控制台触发 `UnicodeEncodeError` 崩溃——shim 现在强制 stdout/stderr 使用 UTF-8。
- 新增**发布前冒烟测试**：CI 在原生 Windows 上运行 `--version`、`--help`、`doctor`、`status`，一旦出现 traceback 或非零退出即中止发布，坏包不再上线。

### v0.1.4 — 上游 `114545c`

- 上游：web token 安全修复、新增 `freehand acp`（Agent Client Protocol v1）、bundled CLI 正确启动 MCP worker，以及 Copilot 登录、模型列表 User-Agent、并行工具结果、undo/rewind、图片预览、数学渲染等修复。
- 本仓库：首次以最小补丁适配 Windows（新增 `_win.py` shim、解除 `win32` 硬拦截、默认工作目录改为 `.`、Electron 查找 `freehand.exe`、新增 NSIS + zip 构建目标），并接入 GitHub Actions 自动构建。

### v0.1.3 — 首个 Windows 构建

- 从上游 0.1.3 源码构建首个非官方 Windows x64 CLI / 便携 zip / NSIS 安装包（沙箱 Wine 交叉编译）。

## 引用

如果 Freehand 对你的研究有帮助，请引用[上游论文](https://arxiv.org/abs/2612.02442)：

```bibtex
@article{zeng2026freehand,
  title  = {Freehand: The Bitter Lesson Comes to Agent Harnesses},
  author = {Zeng, Zezi and Zhao, Yuke and Tian, Muzhao and Yang, Yifan and Dai, Qi and Liu, Bei and Qiu, Kai
            and Zhao, Xinyi and Tian, Yurun and Li, Ji and Zhuang, Bohan and Zhu, Jihua and Luo, Chong},
  journal = {arXiv preprint arXiv:2612.02442},
  year   = {2026}
}
```

## 商标

本仓库为非官方移植，与 Microsoft、OpenAI、Anthropic、Google 无关联，也未获其背书。文中提及 ChatGPT、Codex、Claude、Gemini 等仅用于说明兼容性。商标声明以[上游英文版](https://github.com/microsoft/FreeHand/blob/main/README.md#trademarks)为准。

## 免责声明

本项目为非官方社区移植，不提供任何保证，不建议用于生产环境。使用风险自负。

## 许可证

MIT —— 与上游一致，见 [LICENSE](LICENSE)。
