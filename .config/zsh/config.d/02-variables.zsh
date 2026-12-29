# ─── Environment Variables ───────────────────────────────────────────────────

# Editor
export EDITOR='nvim'
export VISUAL='nvim'
export TERM='xterm-256color'

# Go
export GOPATH="$HOME/go"

# PATH
export PATH="$HOME/.local/bin:$PATH"
export PATH="/usr/local/opt/libpq/bin:$PATH"
export PATH="$PATH:${GOPATH}/bin"  # GOROOT comes from mise

