# ─── Tool Initialisation ─────────────────────────────────────────────────────

# Shell integration
[[ -f ~/.shell-integration.sh ]] && source ~/.shell-integration.sh

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# Mise (polyglot runtime manager) — first, because most tools below
# (zoxide, starship, fzf, gh, nvim, …) are installed by mise
eval "$(mise activate zsh)"

# Zoxide (smart cd)
eval "$(zoxide init zsh)"

# Starship prompt
eval "$(starship init zsh)"

# fzf key bindings: Ctrl-T files, Alt-C directories (Ctrl-R is atuin's, below)
command -v fzf &>/dev/null && source <(fzf --zsh)

# Atuin (searchable shell history; Ctrl-R, up arrow left alone)
eval "$(atuin init zsh --disable-up-arrow)"

# Zellij (terminal multiplexer) – auto-attach or create default session
if [[ -z "$ZELLIJ" && -z "$INTELLIJ_ENVIRONMENT_READER" ]]; then
    if command -v zellij &>/dev/null; then
        eval "$(zellij setup --generate-auto-start zsh)"
    fi
fi
