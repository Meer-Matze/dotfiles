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

# 2. preview：目录用 eza，文件用 bat（和 ^F 的 _FZF_PREVIEW_CMD 同款风格）
# cd / zoxide 跳转时预览目录内容
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --tree --level=2 --color=always $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza --tree --level=2 --color=always $realpath'
# 一般命令的文件参数补全
zstyle ':fzf-tab:complete:*:argument-rest' fzf-preview \
  'if [[ -d $realpath ]]; then eza --tree --level=2 --color=always $realpath;
   elif [[ -f $realpath ]]; then bat --color=always --style=plain,numbers --line-range=:500 $realpath 2>/dev/null;
   fi'
