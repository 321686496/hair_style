#!/usr/bin/env bash
# 安装本地 Git 钩子：每次 commit 后自动双端推送（Gitee + GitHub）
# 用法：bash tools/install-hooks.sh

set -e

ROOT="$(git rev-parse --show-toplevel)"
HOOK="$ROOT/.git/hooks/post-commit"

cat > "$HOOK" <<'EOF'
#!/usr/bin/env bash
# 每次提交后自动双端推送（Gitee + GitHub）
# 临时关闭：git config hairStyle.autopush false
SCRIPT="$(git rev-parse --show-toplevel)/tools/push-both.sh"
if [ -x "$SCRIPT" ]; then
  "$SCRIPT"
else
  bash "$SCRIPT"
fi
EOF

chmod +x "$HOOK"
echo "[install-hooks] 已安装：$HOOK"
