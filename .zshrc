# ─── ZSH Configuration Loader ────────────────────────────────────────────────
# All configuration is split into modular files under ~/.config/zsh/config.d/
# Files are sourced in alphabetical order (use numeric prefixes to control order):
#   00-platform.zsh    - macOS or Linux: plugin paths, Kali defaults
#   01-core.zsh        - Shell options, history
#   02-variables.zsh   - Environment variables, PATH
#   03-plugins.zsh     - Plugins via antidote (incl. Oh My Zsh lib + plugins)
#   04-aliases.zsh     - Shell aliases
#   05-completions.zsh - Completion settings, fzf, docker
#   06-tools.zsh       - Startup eval scripts (zoxide, brew, starship, etc.)
#   07-keybindings.zsh - Key bindings
#   99-late.zsh        - Widget-wrapping plugins (autosuggestions, highlighting)
# ──────────────────────────────────────────────────────────────────────────────

# An FPATH inherited from a parent process (e.g. a Zellij server started
# before a zsh upgrade) can point at a removed zsh version and break
# compinit, add-zsh-hook and friends. Drop missing folders, make sure zsh's
# own functions are there.
typeset -U fpath
fpath=(${^fpath}(N-/) /opt/homebrew/share/zsh/{site-functions,functions}(N-/))

ZSHCONF_DIR="${HOME}/.config/zsh/config.d"

if [[ -d "$ZSHCONF_DIR" ]]; then
    for conf in "${ZSHCONF_DIR}"/*.zsh(N); do
        source "${conf}"
    done
fi
