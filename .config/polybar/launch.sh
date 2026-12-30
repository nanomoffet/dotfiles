#!/bin/sh
# Start one bar per monitor (i3 runs this on every reload)
polybar-msg cmd quit >/dev/null 2>&1
while pgrep -u "$(id -u)" -x polybar >/dev/null; do sleep 0.1; done
logs="${XDG_STATE_HOME:-$HOME/.local/state}"; mkdir -p "$logs"
primary=$(polybar --list-monitors | awk -F: '/primary/{print $1; exit}')
for m in $(polybar --list-monitors | cut -d: -f1); do
  # The tray (network applet, etc.) goes on the primary monitor only
  if [ "$m" = "${primary:-$m}" ]; then bar=main; primary=$m; else bar=secondary; fi
  MONITOR=$m polybar --reload "$bar" >"$logs/polybar-$m.log" 2>&1 &
done
