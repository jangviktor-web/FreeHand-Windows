# Freehand 0.1.4 Preview — Windows x64 (unofficial)

非官方 Windows x64 移植版，基于 microsoft/FreeHand v0.1.4 Preview（上游 commit `114545c`）。

## 下载

- `Freehand-0.1.4-win-x64.exe` — NSIS 安装包（139 MB）
- `Freehand-0.1.4-win-x64.zip` — 便携版（173 MB）
- `Freehand-CLI-0.1.4-win-x64.zip` — 命令行版（26 MB）

SHA-256 见仓库 `SHA256SUMS.txt`。

## 本版变化

- 安全修复：`freehand web` token 不再放 cookie；`doctor` 隐藏代理密码。
- 新增 ACP 会话（`freehand acp`，Agent Client Protocol v1）。
- 桌面端 bundled CLI 可正确启动 MCP worker。
- 多项 bug 修复（Copilot 登录、模型列表 UA、并行工具结果、undo/rewind、图片预览、数学渲染等）。

## 已知限制

- 包未签名，SmartScreen 会提示，需手动「仍要运行」。
- 需要 Git for Windows 提供 `bash` 才能执行命令；纯聊天不需要。
- 非官方移植，上游官方仅支持 macOS / Linux。

## 校验

```powershell
Get-FileHash .\Freehand-0.1.4-win-x64.zip -Algorithm SHA256
# 期望: 7202e0b9c8d1c19389ddc35646b4f3187c5ed47a930ed1245476f38dc4e3e536
```
