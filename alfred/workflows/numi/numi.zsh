#!/bin/zsh
# Alfred Script Filter: evaluate the query with numi-cli.
q="$1"
cli="$HOME/.local/bin/numi-cli"
json_escape() { local s="$1"; s=${s//\\/\\\\}; s=${s//\"/\\\"}; s=${s//$'\t'/ }; s=${s//$'\n'/ }; print -r -- "$s"; }
if [[ -z "$q" ]]; then
  print -r -- '{"items":[{"title":"Type a Numi expression","subtitle":"e.g. 5 km in miles, $100 in EUR, 20% off $80","valid":false}]}'
  exit 0
fi
if [[ ! -x "$cli" ]]; then
  print -r -- '{"items":[{"title":"numi-cli not found","subtitle":"Expected at ~/.local/bin/numi-cli","valid":false}]}'
  exit 0
fi
r=$("$cli" "$q" 2>/dev/null)
if [[ $? -ne 0 || -z "$r" || "$r" == "error" ]]; then
  qe=$(json_escape "$q")
  print -r -- "{\"items\":[{\"title\":\"…\",\"subtitle\":\"Numi can't calculate: $qe\",\"valid\":false}]}"
  exit 0
fi
r=$(json_escape "$r"); qe=$(json_escape "$q")
print -r -- "{\"items\":[{\"title\":\"$r\",\"subtitle\":\"$qe  ·  ↩ copy  ·  ⌘↩ copy and paste\",\"arg\":\"$r\",\"text\":{\"copy\":\"$r\",\"largetype\":\"$r\"}}]}"
