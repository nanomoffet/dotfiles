# ─── Environment Variables ───────────────────────────────────────────────────

# Editor
export EDITOR='nvim'
export VISUAL='nvim'

# Go
export GOPATH="$HOME/go"

# PATH
export PATH="$HOME/.local/bin:$PATH"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
export PATH="$PATH:${GOPATH}/bin"  # GOROOT comes from mise


# Atuin: read the config tracked in this repo (.config/atuin). Without this,
# atuin reads ~/.atuin/config.toml because that folder exists; its history
# database stays in ~/.atuin/data either way.
export ATUIN_CONFIG_DIR="$HOME/.config/atuin"
