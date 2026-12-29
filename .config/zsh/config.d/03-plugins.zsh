# ─── Plugins ─────────────────────────────────────────────────────────────────

# Antidote — plugins listed in ~/.config/zsh/plugins.txt, including Oh My
# Zsh's library and plugins (the `plugins=(...)` array used to be set after
# Oh My Zsh had already loaded, so none of those plugins ever ran). The generated
# load script lives in ~/.cache so nothing is written into the dotfiles repo.
source /opt/homebrew/opt/antidote/share/antidote/antidote.zsh
mkdir -p ~/.cache/antidote
antidote load ~/.config/zsh/plugins.txt ~/.cache/antidote/plugins.zsh

# zsh-autosuggestions and zsh-syntax-highlighting load last, in 99-late.zsh.
