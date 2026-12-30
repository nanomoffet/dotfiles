#!/bin/sh
# Toggle the drop-down terminal (Ghostty's quick terminal on the Mac).
# i3 starts one at login; if it was closed, start a new one.
if ! i3-msg -q '[class="dropdown"] scratchpad show' 2>/dev/null; then
  kitty --class dropdown &
fi
