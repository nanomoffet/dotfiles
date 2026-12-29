# ---------------------------------------------------------------------------
# Most everyday CLI tools (bat, fd, eza, fzf, gh, jq, lazygit, neovim, ripgrep,
# starship, yazi, zoxide, uv, node, python, go, ...) are installed by mise from
# .config/mise/config.toml, not from here. Setapp apps are listed in README.md.
# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
# Taps
# ---------------------------------------------------------------------------
tap "anthropics/tap"
tap "ankitpokhrel/jira-cli"
tap "atlassian/acli"
tap "felixkratz/formulae"
tap "heroku/brew"
tap "isacikgoz/taps"
tap "koekeishiya/formulae"
tap "miniscruff/envexample", "https://github.com/miniscruff/envexample"
tap "ms-jpq/sad"
tap "nikitabobko/tap"
tap "osx-cross/arm"
tap "osx-cross/avr"
tap "qmk/qmk"

# ---------------------------------------------------------------------------
# Core / Libraries
# ---------------------------------------------------------------------------
brew "bash"
brew "zsh"
brew "libpng"
brew "freetype"
brew "cairo"
brew "jpeg"
brew "webp"
brew "jpeg-xl"
brew "aom"
brew "libffi"
brew "libgit2"
brew "libpq"
brew "librist"
brew "libmicrohttpd"
brew "zlib"
brew "pycparser"
brew "cffi"
brew "cryptography"
brew "unbound"
brew "gnutls"
brew "openjpeg"
brew "leptonica"
brew "tesseract"

# ---------------------------------------------------------------------------
# CLI Tools
# ---------------------------------------------------------------------------
brew "ast-grep"
brew "broot"
brew "btop"
brew "d2"
brew "ffmpeg"
brew "gping"
brew "grc"
brew "imagemagick"
brew "neofetch"
brew "nerdfetch"
brew "nowplaying-cli"
brew "parallel"
brew "pngpaste"
brew "pngquant"
brew "poppler"
brew "procs"
brew "rcm"
brew "stow"                         # links this repo into ~ (see justfile)
brew "gitleaks"                     # blocks commits that contain secrets
brew "tree-sitter-cli"              # builds Neovim treesitter parsers (`:checkhealth lazyvim`)
brew "rm-improved"
brew "sevenzip"
brew "switchaudio-osx"
brew "yq"
brew "zellij"

# ---------------------------------------------------------------------------
# Git
# ---------------------------------------------------------------------------
brew "git-delta"
brew "git-lfs"
brew "gitbatch"

# ---------------------------------------------------------------------------
# Languages & Runtimes
# ---------------------------------------------------------------------------
brew "gradle"
brew "lua"
brew "mise"
brew "rust"
brew "delve"
brew "openjdk@21"
brew "python@3.10"
brew "python@3.11"
brew "python@3.12"

# ---------------------------------------------------------------------------
# Terminal workflow (added 2026-12-29)
# ---------------------------------------------------------------------------
brew "atuin"
brew "dua-cli"
brew "fzf-tab"
brew "jless"
brew "just"
brew "macmon"
brew "posting"
brew "glow"
brew "k9s"
brew "mas"
# harlequin: install with `uv tool install 'harlequin[postgres,mysql]'` (the brew formula pulls ~3 GB of deps)

# ---------------------------------------------------------------------------
# Databases
# ---------------------------------------------------------------------------
brew "postgresql@18"

# ---------------------------------------------------------------------------
# Docker & Kubernetes
# ---------------------------------------------------------------------------
brew "colima"
brew "docker"                       # CLI; the engine runs in colima
brew "docker-compose"
brew "docker-credential-helper"
brew "kubernetes-cli"

# ---------------------------------------------------------------------------
# API & Code Generation
# ---------------------------------------------------------------------------
brew "openapi-generator"

# ---------------------------------------------------------------------------
# Zsh Plugins
# ---------------------------------------------------------------------------
brew "antidote"                     # plugin list: .config/zsh/plugins.txt
brew "zsh-autosuggestions"
brew "zsh-history-substring-search"
brew "zsh-syntax-highlighting"

# ---------------------------------------------------------------------------
# Window Management & Bar
# ---------------------------------------------------------------------------
brew "felixkratz/formulae/borders"
brew "felixkratz/formulae/sketchybar"
brew "felixkratz/formulae/svim"     # SketchyVim: Vim keys in text fields

# ---------------------------------------------------------------------------
# Third-party CLIs
# ---------------------------------------------------------------------------
brew "ankitpokhrel/jira-cli/jira-cli"
brew "atlassian/acli/acli"
brew "heroku/brew/heroku"
brew "isacikgoz/taps/tldr"

# ---------------------------------------------------------------------------
# QMK / Embedded
# ---------------------------------------------------------------------------
brew "osx-cross/arm/arm-gcc-bin@10"
brew "osx-cross/avr/avr-gcc@8", link: true
brew "qmk/qmk/qmk"

# ---------------------------------------------------------------------------
# Casks
# ---------------------------------------------------------------------------
cask "android-commandlinetools"
cask "anthropics/tap/ant"
cask "claude-code"
cask "nikitabobko/tap/aerospace"
cask "alfred"
cask "homerow"
cask "mitmproxy"
cask "firefox"
cask "font-fira-code-nerd-font"
cask "font-fira-mono-nerd-font"
cask "font-monaspace"
cask "font-noto-color-emoji"
cask "font-symbols-only-nerd-font"
cask "postman"
cask "qmk-toolbox"
cask "sf-symbols"
cask "ghostty"
cask "leader-key"                   # Hyper+Space launcher, config in .config/leader-key

# ---------------------------------------------------------------------------
# Mac App Store (needs `mas` and an App Store sign-in)
# ---------------------------------------------------------------------------
mas "Bible Study", id: 472790630

# ---------------------------------------------------------------------------
# Go packages
# ---------------------------------------------------------------------------
go "github.com/air-verse/air"
go "github.com/go-delve/delve/cmd/dlv"
go "github.com/miniscruff/envexample"
go "github.com/daixiang0/gci"
go "github.com/golangci/golangci-lint/cmd/golangci-lint"
go "github.com/princjef/gomarkdoc/cmd/gomarkdoc"
go "github.com/charmbracelet/gum"
go "github.com/swaggo/swag/cmd/swag"
