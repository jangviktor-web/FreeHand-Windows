#!/bin/bash
# 一键推送到 GitHub 公开仓库（需要写权限 token）
# 用法: GITHUB_TOKEN=<有 repo scope 的 token> bash push.sh
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKSPACE="/workspace"
REPO="jangviktor-web/FreeHand-Windows"
TOKEN="${GITHUB_TOKEN:-}"

if [ -z "$TOKEN" ]; then
    echo "请设置 GITHUB_TOKEN（需要 repo / workflow 写权限）" >&2
    exit 1
fi

cd "$REPO_DIR"
git init -q -b main 2>/dev/null || git checkout -q -b main
git config user.name "Jangviktor"
git config user.email "jangviktor@users.noreply.github.com"

# 文本文件进仓库（二进制走 Release）
cp "$WORKSPACE/Freehand-0.1.4-Windows-构建说明.md" .
cp "$WORKSPACE/freehand-windows-014.patch" .
cp "$WORKSPACE/Freehand-0.1.4-win-x64.exe" "$WORKSPACE/Freehand-0.1.4-win-x64.zip" "$WORKSPACE/Freehand-CLI-0.1.4-win-x64.zip" /tmp/ 2>/dev/null || true
sha256sum "$WORKSPACE"/Freehand-0.1.4-win-x64.exe \
          "$WORKSPACE"/Freehand-0.1.4-win-x64.zip \
          "$WORKSPACE"/Freehand-CLI-0.1.4-win-x64.zip \
          "$WORKSPACE"/freehand-windows-014.patch > SHA256SUMS.txt

git add README.md RELEASE_NOTES.md SHA256SUMS.txt \
        Freehand-0.1.4-Windows-构建说明.md freehand-windows-014.patch
git commit -q -m "Add Freehand 0.1.4 Windows x64 build (unofficial)" || true

echo "=== 推送源码文件 ==="
git push "https://x-access-token:${TOKEN}@github.com/${REPO}.git" main:main

echo "=== 创建 Release 并上传二进制 ==="
AUTH="Authorization: Bearer $TOKEN"
UA="User-Agent: codebuddy"
REL=$(curl -sS -H "$AUTH" -H "$UA" -H "Accept: application/vnd.github+json" \
    -X POST "https://api.github.com/repos/${REPO}/releases" \
    -d '{"tag_name":"v0.1.4","name":"Freehand 0.1.4 Preview — Windows x64 (unofficial)","body":"非官方 Windows x64 移植版，详见 README。","draft":false,"prerelease":true}')
UPLOAD_URL=$(echo "$REL" | python3 -c "import sys,json; print(json.load(sys.stdin).get('upload_url','').split('{')[0])" 2>/dev/null || true)

if [ -z "$UPLOAD_URL" ]; then
    echo "Release 创建失败（可能已存在或权限不足），尝试查已有 Release:"
    UPLOAD_URL=$(curl -sS -H "$AUTH" -H "$UA" \
        "https://api.github.com/repos/${REPO}/releases/tags/v0.1.4" | \
        python3 -c "import sys,json; print(json.load(sys.stdin).get('upload_url','').split('{')[0])")
fi

for f in Freehand-0.1.4-win-x64.exe Freehand-0.1.4-win-x64.zip Freehand-CLI-0.1.4-win-x64.zip; do
    echo "上传 $f ..."
    curl -sS -H "$AUTH" -H "$UA" -H "Content-Type: application/octet-stream" \
        --data-binary "@$WORKSPACE/$f" \
        "${UPLOAD_URL}?name=$f" -o /dev/null -w "  HTTP=%{http_code}\n"
done

echo "完成。"
