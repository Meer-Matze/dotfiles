# ~/.config/zsh/prompt.zsh

# Prevent Python virtualenv from polluting the prompt
export VIRTUAL_ENV_DISABLE_PROMPT=1

FUNCNEST=100

if [[ -o interactive ]]; then
  typeset -g _starship_bin=$(whence -p starship)
  if [[ -n $_starship_bin ]]; then
    local _cache="${XDG_CACHE_HOME:-$HOME/.cache}/starship.init.zsh"
    # 缓存不存在 / 为空 / 二进制比缓存新（升级了）→ 重新生成
    if [[ ! -s $_cache || $_starship_bin -nt $_cache ]]; then
      mkdir -p $_cache:h
      starship init zsh --print-full-init >| $_cache
    fi
    source $_cache
  fi
  unset _starship_bin _cache
fi

