#!/bin/sh
# The terminal i3 opens: Ghostty if it was built (setup-kali.sh --ghostty),
# otherwise kitty (from apt, part of Kali's i3 desktop)
for t in "$HOME/.local/bin/ghostty" ghostty; do
  command -v "$t" >/dev/null 2>&1 && exec "$t" "$@"
done
exec kitty "$@"
