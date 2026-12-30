# ─── Platform ────────────────────────────────────────────────────────────────
# The same config runs on macOS (Homebrew) and Kali/Debian (apt). Only the
# paths that differ are set here; every other file just uses these.

if [[ $OSTYPE == darwin* ]]; then
    DOT_OS=macos
    _zsh_antidote=/opt/homebrew/opt/antidote/share/antidote/antidote.zsh
    _zsh_fzf_tab=/opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh
    _zsh_autosuggest=/opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    _zsh_highlight=/opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    # Wordlists: same layout as Kali's /usr/share/wordlists (`just wordlists`)
    export WORDLISTS=$HOME/.local/share/wordlists
else
    DOT_OS=linux
    # apt packages: zsh-antidote, zsh-autosuggestions, zsh-syntax-highlighting.
    # fzf-tab isn't packaged: setup-kali.sh clones a pinned tag.
    _zsh_antidote=/usr/share/zsh-antidote/antidote.zsh
    _zsh_fzf_tab=${XDG_DATA_HOME:-$HOME/.local/share}/fzf-tab/fzf-tab.zsh
    _zsh_autosuggest=/usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    _zsh_highlight=/usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

    # Kali's wordlists package: rockyou.txt.gz, seclists -> /usr/share/seclists
    export WORDLISTS=/usr/share/wordlists

    # Kept from Kali's default .zshrc: colour by default, and
    # command-not-found ("foo: command not found… install it with apt…").
    alias ip='ip --color=auto'
    alias diff='diff --color=auto'
    [[ -r /etc/zsh_command_not_found ]] && source /etc/zsh_command_not_found
fi
