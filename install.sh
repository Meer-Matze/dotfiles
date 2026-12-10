#!/usr/bin/env bash
# 把仓库内的配置链接到 ~/.config 与 ~/.zshenv。
# 幂等：重复执行只会输出 ok；已存在的真实文件/目录会先备份到
# ~/.dotfiles-backup/<时间戳>/，不会删除任何配置。
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link() {
  local src="$1" dst="$2"

  if [[ -L "$dst" && "$(readlink -f "$dst")" == "$src" ]]; then
    echo "ok   $dst"
    return
  fi

  if [[ -e "$dst" || -L "$dst" ]]; then
    # 目录重命名要求目录本身可写；root 属主的配置目录需先 chown
    if [[ -d "$dst" && ! -w "$dst" ]]; then
      echo "错误：$dst 存在，但属主是 $(stat -c '%U' "$dst")，当前用户无法移动。" >&2
      echo "      请先执行：sudo chown -R $(id -un):$(id -gn) \"$dst\"" >&2
      exit 1
    fi
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    echo "bak  $dst -> $BACKUP/"
  fi

  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "link $dst -> $src"
}

# zsh 运行时目录（history / completion cache），无需 sudo
mkdir -p "$HOME/.local/state/zsh" "$HOME/.cache/zsh"

link "$DOTFILES/zsh/.zshenv.bootstrap" "$HOME/.zshenv"
link "$DOTFILES/zsh"                   "$HOME/.config/zsh"
link "$DOTFILES/nvim"                  "$HOME/.config/nvim"
link "$DOTFILES/fastfetch"             "$HOME/.config/fastfetch"

# 登录 shell 不是 zsh 时给出提示；只有显式传 --chsh 才会修改（可能需要密码）
if [[ "$SHELL" != *zsh ]]; then
  if [[ "${1:-}" == "--chsh" ]]; then
    chsh -s "$(command -v zsh)"
  else
    echo "提示：当前登录 shell 是 $SHELL；如需切换：chsh -s $(command -v zsh)"
  fi
fi

echo
echo "完成。新开一个终端，或执行 exec zsh 使配置生效。"
