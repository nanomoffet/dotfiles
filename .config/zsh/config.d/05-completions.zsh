# ─── Completions ─────────────────────────────────────────────────────────────

# Completion style
zstyle ':completion:*' menu select

# Docker CLI completions
fpath=($HOME/.docker/completions $fpath)

# Init completions (must be after fpath modifications)
autoload -Uz compinit && compinit

# fzf-tab (fuzzy Tab completion; must load after compinit)
[[ -f /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh ]] && source /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh
