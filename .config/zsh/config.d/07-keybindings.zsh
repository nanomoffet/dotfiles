# ─── Key Bindings ────────────────────────────────────────────────────────────

# Vi mode
bindkey -v
# Wait 10 ms (not the default 400) for the rest of an Escape sequence, so
# leaving insert mode is instant.
KEYTIMEOUT=1

# Up/Down search history for what's already typed (zsh-history-substring-
# search). Atuin keeps Ctrl-R and leaves the arrows alone.
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OA' history-substring-search-up
bindkey '^[OB' history-substring-search-down
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down
