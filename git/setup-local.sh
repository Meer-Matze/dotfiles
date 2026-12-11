#!/usr/bin/env bash
# 交互式生成/更新本机 Git 私有配置（不入库）。
# 直接回车表示不修改该项。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TARGET="$SCRIPT_DIR/config.local"

prompt() {
  local key="$1" label="$2" example="$3" current value
  current="$(git config --file "$TARGET" --get "$key" 2>/dev/null || true)"

  echo "$label"
  if [[ -n "$example" ]]; then
    echo "  示例: $example"
  fi
  if [[ -n "$current" ]]; then
    echo "  当前: $current"
    printf '  输入新值 / 直接回车不修改: '
  else
    echo "  当前: (未设置)"
    printf '  输入值 / 直接回车跳过: '
  fi

  IFS= read -r value || true
  if [[ -n "$value" ]]; then
    git config --file "$TARGET" "$key" "$value"
    echo "  -> 已设置 $key"
  else
    echo "  -> 未修改"
  fi
  echo
}

echo "配置本机 Git 私有配置"
echo "目标文件: $TARGET"
echo "此文件包含机器相关/隐私信息，已被 .gitignore 忽略，不会入库。"
echo "提示：直接回车 = 不修改该项（保留原值或保持未设置）。"
echo

if [[ ! -f "$TARGET" ]]; then
  cat > "$TARGET" <<'EOF'
# 本机私有配置（不入库）。由 git/setup-local.sh 生成/更新。
# 可放置 user.name / user.email / credential.helper 等机器或个人相关信息。
EOF
  echo "已创建 $TARGET"
  echo
fi

prompt "user.name" \
  "Git 用户名（提交时显示的名字）" \
  "Your Name"

prompt "user.email" \
  "Git 邮箱（提交时使用的邮箱）" \
  "you@example.com"

prompt "credential.helper" \
  "凭据助手（用于保存/读取 Git 凭据；按系统填写，留空可跳过）" \
  "cache --timeout=3600  或  /path/to/git-credential-manager"

echo "完成。当前本地配置（$TARGET）："
if git config --file "$TARGET" --list >/dev/null 2>&1 && [[ -n "$(git config --file "$TARGET" --list)" ]]; then
  git config --file "$TARGET" --list | sed 's/^/  /'
else
  echo "  (空)"
fi
