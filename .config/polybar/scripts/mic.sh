#!/bin/sh
# Microphone indicator (SketchyBar's mic item): red when the mic is live.
# Click toggles mute. Needs pactl (pulseaudio-utils / pipewire-pulse).
case "$1" in
toggle) pactl set-source-mute @DEFAULT_SOURCE@ toggle; exit ;;
esac
if pactl get-source-mute @DEFAULT_SOURCE@ 2>/dev/null | grep -q 'yes'; then
  echo '%{F#565f89}󰍭%{F-}'   # muted
else
  echo '%{F#f7768e}󰍬%{F-}'   # live
fi
