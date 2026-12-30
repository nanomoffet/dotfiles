# ─── Aliases ─────────────────────────────────────────────────────────────────

# Editor
alias vim='nvim'
alias zshconfig="vim ~/.zshrc"

# Language defaults
alias python='python3'
alias pip='pip3'

# Modern CLI replacements
eza_params=(--group-directories-first --icons=auto)
alias cat='bat'                        # theme: .config/bat/config
alias top='btop'
alias ls='eza $eza_params'
alias l='eza --git-ignore $eza_params'
alias ll='eza --all --header --long $eza_params'
alias llm='eza --all --header --long --sort=modified $eza_params'
alias la='eza -lbhHigUmuSa'
alias lx='eza -lbhHigUmuSa@'
alias lt='eza --tree $eza_params'
alias tree='eza --tree $eza_params'

# Tools
# The dotfiles recipes from any folder: dot link, dot check, dot vault-create, ...
alias dot='just --justfile ~/dotfiles/justfile --working-directory ~/dotfiles'
alias lzd='lazydocker'
[[ $DOT_OS == macos ]] && alias bd="/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay"

# Mise shortcuts
alias m='mise'
alias mr='mise run'
alias mu='mise use'
alias mt='mise trust'
alias dc='mise run debugchoose'

# Shell
alias xz="exec zsh"

# Scripts
alias pra="$HOME/.scripts/pull-request-approvals.sh"
alias prc="$HOME/.scripts/pull-request-close.sh"
