# ─── Completions ─────────────────────────────────────────────────────────────

# Completion style
zstyle ':completion:*' menu select
# Colored completion lists (Oh My Zsh's defaults, set here since only its
# library is loaded now)
zstyle ':completion:*' list-colors 'di=1;36' 'ln=35' 'so=32' 'pi=33' 'ex=31' 'bd=34;46' 'cd=34;43' 'su=30;41' 'sg=30;46' 'tw=30;42' 'ow=30;43'

# Docker CLI completions
fpath=($HOME/.docker/completions $fpath)

# Init completions (must be after fpath modifications)
autoload -Uz compinit && compinit

# fzf-tab (fuzzy Tab completion; must load after compinit)
[[ -f /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh ]] && source /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh
