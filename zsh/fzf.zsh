# =========================================================
# fzf
# =========================================================

export FZF_DEFAULT_COMMAND='fd --type f --hidden --strip-cwd-prefix'  # strip-cwd-prefix removes the leading ./ from results

# Ctrl-T uses fd
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# UI
export FZF_DEFAULT_OPTS='
  --height=60%
  --layout=reverse
  --border=rounded
  --prompt="  "
  --pointer="  "
  --preview-window=right:65%:wrap:border-left
'

export _FZF_PREVIEW_CMD='bat --color=always --style=plain,numbers --line-range=:500 {}'
export FZF_CTRL_T_OPTS="--preview '$_FZF_PREVIEW_CMD'"

# Ctrl+F: file picker excluding hidden files
_fzf_file_no_hidden() {
  local cmd result
  cmd="${FZF_DEFAULT_COMMAND/--hidden /}"
  result=$(eval "${cmd:-find . -type f}" | fzf --preview "$_FZF_PREVIEW_CMD") \
    && LBUFFER+="$result"  # LBUFFER is the text left of the cursor
  zle reset-prompt
}
zle -N _fzf_file_no_hidden

# =========================================================
# fzf-tab: make the Tab completion UI match ^R / ^F
# =========================================================

# 1. 让 fzf-tab 跟随 FZF_DEFAULT_OPTS
zstyle ':fzf-tab:*' use-fzf-default-opts yes

# ---------------------------------------------------------
# 2. 预览规则（zstyle 按最具体的模式匹配，优先级从高到低）
# ---------------------------------------------------------

# cd / zoxide 跳转：预览目录树
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --tree --level=2 --color=always $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza --tree --level=2 --color=always $realpath'

# 选项/参数补全（-x / --xxx）：左侧保持紧凑列表，描述全文放到右侧预览区自动换行
zstyle ':fzf-tab:complete:-command-:*' fzf-preview \
  'print -rP -- "%F{cyan}%B$word%b%f"$'"'\n\n'"'"$desc"'
zstyle ':fzf-tab:complete:-command-:*' fzf-preview-window 'right:50%:wrap'

# 环境变量补全（$FOO<Tab> / export / unset）：预览变量的值
zstyle ':fzf-tab:complete:(-parameter-|-brace-parameter-|export|unset|expand):*' \
  fzf-preview 'print -rP -- "${(P)word}"'

# 兜底：所有其他补全 —— 是目录/文件就预览，否则把候选词和描述放到右侧
# （同时保证任何补全菜单都是全宽布局，而不是缩在左边）
zstyle ':fzf-tab:complete:*' fzf-preview \
  'if [[ -d $realpath ]]; then
     eza --tree --level=2 --color=always $realpath
   elif [[ -f $realpath ]]; then
     bat --color=always --style=plain,numbers --line-range=:500 $realpath 2>/dev/null
   else
     print -rP -- "$word"$'"'\n\n'"'"$desc"
   fi'
