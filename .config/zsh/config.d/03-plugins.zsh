# ─── Plugins ─────────────────────────────────────────────────────────────────

# Antidote — plugins listed in ~/.config/zsh/plugins.txt, including Oh My
# Zsh's library and plugins (the `plugins=(...)` array used to be set after
# Oh My Zsh had already loaded, so none of those plugins ever ran). The generated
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
