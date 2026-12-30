# Dotfiles helpers. Run `just` in ~/dotfiles to list them.
# Works on macOS and Kali: on Linux, the macOS-only configs below aren't linked.

# Not linked on Linux: macOS apps, and personal mail/calendar (kept off Kali)
# Not linked on macOS: the Linux desktop (i3 and friends; see setup-kali.sh)
stow_ignore := if os() == "linux" { `for x in aerospace sketchybar borders karabiner leader-key svim aerc khal vdirsyncer; do printf -- "--ignore=%s " "$x"; done` } else { `for x in i3 polybar picom rofi dunst kitty '\.xsessionrc'; do printf -- "--ignore=%s " "$x"; done` }
# Every config lives in this repo; ~/.config/<app> is a symlink to it (GNU Stow).

# Pentest recipes (vault, Kali container/VM, wordlists, browser): pentest.just
import 'pentest.just'

# List the recipes
default:
    @just --list

# Check that every config is linked into ~, nothing is broken, no secrets are committed
check:
    #!/usr/bin/env bash
    set -u
    cd "{{justfile_directory()}}"
    plan=$(stow -n -v -d . -t ~ {{stow_ignore}} . 2>&1 | grep -v "simulation mode")
    if [ -z "$plan" ]; then echo "✓ every config is linked"; else echo "$plan"; echo "✗ fix with: just link"; fi
    broken=$(find ~ ~/.config -maxdepth 1 -type l ! -exec test -e {} \; -print)
    if [ -z "$broken" ]; then echo "✓ no broken links in ~ or ~/.config"; else echo "✗ broken links:"; echo "$broken"; fi
    if gitleaks git --redact --no-banner . >/dev/null 2>&1; then echo "✓ gitleaks: no secrets in history"; else echo "✗ gitleaks found a secret: gitleaks git -v ."; fi
    git status --short

# Re-create the links (after a pull adds a config, or a link was deleted)
link:
    @# ~/.ssh must be a real folder: if it were missing, Stow would link the whole
    @# folder into this (public) repo, and keys would be written into it
    @mkdir -p ~/.ssh && chmod 700 ~/.ssh
    stow --restow -v -d "{{justfile_directory()}}" -t ~ {{stow_ignore}} .
    @# aerc on macOS reads ~/Library/Preferences/aerc, not ~/.config/aerc
    @if [ "{{os()}}" = macos ] && [ ! -e ~/Library/Preferences/aerc ]; then ln -sv ~/.config/aerc ~/Library/Preferences/aerc; fi

# Start tracking an app's config: moves ~/.config/NAME into the repo and links it back
adopt name:
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{justfile_directory()}}"
    src="$HOME/.config/{{name}}"
    if [ -L "$src" ]; then echo "$src is already a link"; exit 1; fi
    if [ ! -e "$src" ]; then echo "$src does not exist"; exit 1; fi
    if [ -e ".config/{{name}}" ]; then echo ".config/{{name}} is already in the repo"; exit 1; fi
    mv "$src" ".config/{{name}}"
    stow -v -d . -t ~ .
    echo "Now tracked. Check it holds no secrets, then: git add .config/{{name}}"

# Install Neovim plugins at the versions pinned in lazy-lock.json (new machine / after a pull)
nvim-restore:
    nvim --headless "+Lazy! restore" +qa

# Time interactive zsh startup outside Zellij (10 runs after 3 warm-ups). Over ~0.5 s, a plugin or tool init got slow:
# find it with `zsh -i -c 'zmodload zsh/zprof; source ~/.zshrc; zprof' | head -20`
startup:
    ZELLIJ_NO_AUTOSTART=1 hyperfine --warmup 3 --runs 10 --shell=none 'zsh -i -c exit'
