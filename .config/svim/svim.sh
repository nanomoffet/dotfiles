#!/bin/sh
# Run by SketchyVim whenever the mode or command line changes.
# Shows the mode (and any : command) in SketchyBar next to the app name;
# hidden in insert mode.
if [ -z "$MODE" ] || [ "$MODE" = "I" ]; then
  /opt/homebrew/bin/sketchybar --set svim.mode drawing=off
else
  /opt/homebrew/bin/sketchybar --move svim.mode before front_app \
                               --set svim.mode drawing=on label="[$MODE]${CMDLINE:+ :$CMDLINE}"
fi
