# ─── Late plugins ────────────────────────────────────────────────────────────
# These wrap ZLE widgets, so they load after everything that defines one
# (fzf-tab, fzf, atuin, history-substring-search). Syntax highlighting last.
# Both installed by Homebrew (Brewfile).
source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
