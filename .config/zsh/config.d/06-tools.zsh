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

# Zellij tab renaming – keep tab name in sync with current directory
if [[ -n "$ZELLIJ" ]]; then
    _zellij_tab_rename() { zellij action rename-tab "$(basename "$PWD")"; }
    autoload -Uz add-zsh-hook
    add-zsh-hook chpwd _zellij_tab_rename
    _zellij_tab_rename   # set name on shell start
fi

# Yazi – shell wrapper that changes CWD on exit
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}
