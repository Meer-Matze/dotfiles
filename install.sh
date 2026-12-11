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
    # 备份时保留相对路径，避免不同目录下的同名文件（如 bat/config 与 ssh/config）互相覆盖
    local rel="${dst#"$HOME"/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$dst" "$BACKUP/$rel"
    echo "bak  $dst -> $BACKUP/$rel"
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
link "$DOTFILES/git"                   "$HOME/.config/git"
link "$DOTFILES/bat"                   "$HOME/.config/bat"
link "$DOTFILES/tealdeer"              "$HOME/.config/tealdeer"
link "$DOTFILES/lf"                    "$HOME/.config/lf"
# 只链接 config，保留 ~/.ssh 下本机的私钥与 known_hosts
link "$DOTFILES/ssh/config"            "$HOME/.ssh/config"

# 旧版 ~/.gitconfig 迁移：避免与 ~/.config/git/config 重复生效
if [[ -f "$HOME/.gitconfig" && ! -L "$HOME/.gitconfig" ]]; then
  mkdir -p "$BACKUP"
  mv "$HOME/.gitconfig" "$BACKUP/"
  echo "bak  $HOME/.gitconfig -> $BACKUP/ (已迁移到 ~/.config/git/)"
fi

# 登录 shell 不是 zsh 时给出提示；只有显式传 --chsh 才会修改（可能需要密码）
if [[ "$SHELL" != *zsh ]]; then
  if [[ "${1:-}" == "--chsh" ]]; then
    chsh -s "$(command -v zsh)"
  else
    echo "提示：当前登录 shell 是 $SHELL；如需切换：chsh -s $(command -v zsh)"
  fi
fi

# 本机 Git 私有配置（姓名/邮箱/凭据助手等，不入库）
if [[ -t 0 && -t 1 ]]; then
  echo
  read -r -p "是否现在配置本机 Git 私有信息（user.name/email、credential.helper）？[y/N] " ans
  if [[ "$ans" =~ ^[Yy]$ ]]; then
    "$DOTFILES/git/setup-local.sh"
  else
    echo "提示：稍后可执行 $DOTFILES/git/setup-local.sh 配置本机私有 Git 信息。"
  fi
else
  echo "提示：执行 $DOTFILES/git/setup-local.sh 配置本机私有 Git 信息（user.name/email、credential.helper 等）。"
fi

echo
echo "完成。新开一个终端，或执行 exec zsh 使配置生效。"
