# ─── Late plugins ────────────────────────────────────────────────────────────
# These wrap ZLE widgets, so they load after everything that defines one
# (fzf-tab, fzf, atuin, history-substring-search). Syntax highlighting last.
# Homebrew on macOS, apt on Kali (paths: 00-platform.zsh).
source $_zsh_autosuggest
source $_zsh_highlight
