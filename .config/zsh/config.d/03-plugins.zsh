# ─── Plugins ─────────────────────────────────────────────────────────────────

# Oh My Zsh plugins
plugins=(
    git
    docker
    colorize
    colored-man-pages
    fasd
    gh
    golang
    mise
    z
    vi-mode
)

# Antidote — plugins listed in ~/.config/zsh/plugins.txt. The generated
# load script lives in ~/.cache so nothing is written into the dotfiles repo.
source /opt/homebrew/opt/antidote/share/antidote/antidote.zsh
mkdir -p ~/.cache/antidote
antidote load ~/.config/zsh/plugins.txt ~/.cache/antidote/plugins.zsh

# Autosuggestions (installed via Homebrew)
# HOMEBREW_PREFIX may not be set yet if brew shellenv hasn't been evaluated,
# so resolve it explicitly here.
_brew_prefix="${HOMEBREW_PREFIX:-$(/opt/homebrew/bin/brew --prefix 2>/dev/null)}"
[[ -f "$_brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$_brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
unset _brew_prefix
