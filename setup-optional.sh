# shellcheck shell=bash
# ---------------------------------------------------------------------------
# Optional sets for setup.sh, sourced by it (needs its run_cmd, diag_* and
# ask_default helpers, and DOTFILES_DIR / DRY_RUN / AUTO_YES / YES_FLAG / PERSONAL / PENTEST).
#
#   --personal  personal_install  / personal_remove   (Brewfile.personal, Setapp settings)
#   --pentest   pentest_install   / pentest_remove    (Brewfile.pentest, uv tools, PentestGPT)
#
# A normal run only installs the sets it's given. `--update` makes this Mac
# match the flags exactly: it installs the sets given and removes the others
# (update_optional, below), and skips the rest of setup.sh.
#
# Removal takes away what setup installed (Homebrew/App Store entries, uv tools,
# links, settings). Your data stays: PentestGPT's checkout, wordlists, the
# engagement vault, the Kali image, the Firefox profile, ~/qmk_firmware.
# ---------------------------------------------------------------------------

PENTEST_UV_TOOLS=(impacket bloodhound-ce frida-tools objection 'git+https://github.com/Pennyw0rth/NetExec@v1.6.0')
PENTEST_UV_NAMES=(impacket bloodhound-ce frida-tools objection netexec)
PENTESTGPT_BINS=(pentestgpt-legacy pentestgpt-legacy-connection pentestgpt-agent pentestgpt-agent-audit)
SETAPP_LOGIN_APPS=("CleanShot X" "Lungo" "Bartender" "PixelSnap")
# Native screenshot shortcuts CleanShot X takes over: "id key keycode modifiers"
SCREENSHOT_HOTKEYS=("28 51 20 1179648" "29 51 20 1441792" "30 52 21 1179648" "31 52 21 1441792" "184 53 23 1179648")

pj() { run_cmd just --justfile "$DOTFILES_DIR/justfile" "$@"; }
uv_cmd() { if command -v uv &>/dev/null; then uv "$@"; else mise exec uv -- uv "$@"; fi; }

# ─── Shared helpers ─────────────────────────────────────────────────────────

# Login items for menu-bar apps (only those installed; Setapp apps live in /Applications/Setapp)
add_login_items() {
  local app app_path dir
  for app in "$@"; do
    app_path=""
    for dir in /Applications/Setapp /Applications; do
      [ -d "$dir/$app.app" ] && { app_path="$dir/$app.app"; break; }
    done
    if [ -z "$app_path" ]; then
      diag_skip "Login item: $app (not installed)"
      continue
    fi
    if $DRY_RUN; then
      echo "  [dry-run] add login item $app_path"
    elif login_item_exists "$app"; then
      diag_ok "Login item: $app (already set)"
    else
      osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"$app_path\", hidden:true}" >/dev/null &&
        diag_ok "Login item: $app" || diag_fail "Login item: $app"
    fi
  done
}

login_item_exists() {
  osascript -e 'tell application "System Events" to get the name of every login item' 2>/dev/null |
    tr ',' '\n' | sed 's/^ *//' | grep -qxF "$1"
}

# Turn the native screenshot shortcuts off (1st arg 0) or back on (1)
set_screenshot_hotkeys() {
  local enabled="$1" hk hk_id p1 p2 p3
  # Their key values must be kept, or macOS may restore the defaults.
  for hk in "${SCREENSHOT_HOTKEYS[@]}"; do
    read -r hk_id p1 p2 p3 <<<"$hk"
    run_cmd defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
      -dict-add "$hk_id" "{ enabled = $enabled; value = { parameters = ($p1, $p2, $p3); type = standard; }; }"
  done
  run_cmd /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true
}

# Are the native screenshot shortcuts off? (⇧⌘3, ID 28, as the marker)
screenshot_hotkeys_off() {
  [ "$(/usr/libexec/PlistBuddy -c 'Print :AppleSymbolicHotKeys:28:enabled' \
    "$HOME/Library/Preferences/com.apple.symbolichotkeys.plist" 2>/dev/null)" = false ]
}

# Entries of a Brewfile, one per line: "tap NAME", "brew NAME", "cask NAME", "mas ID NAME"
brewfile_entries() {
  sed -nE \
    -e 's/^(tap|brew|cask)[[:space:]]+"([^"]+)".*/\1 \2/p' \
    -e 's/^mas[[:space:]]+"([^"]+)",[[:space:]]*id:[[:space:]]*([0-9]+).*/mas \2 \1/p' "$1"
}

# Installed entries of Brewfile $1 that no Brewfile in use (main + $2…) also lists.
# Prints "kind name" (mas: "mas ID NAME"); taps last, so formulas go before their tap.
brewfile_removals() {
  local file="$1"; shift
  local keep kind name rest
  keep="$(for f in "$DOTFILES_DIR/Brewfile" "$@"; do brewfile_entries "$f"; done | awk '{print $1" "$2}' | sort -u)"
  local installed_formulae installed_casks installed_taps installed_mas
  installed_formulae="$(brew list --formula --full-name 2>/dev/null)"
  installed_casks="$(brew list --cask --full-name 2>/dev/null)"
  installed_taps="$(brew tap 2>/dev/null)"
  installed_mas="$(command -v mas &>/dev/null && mas list 2>/dev/null | awk '{print $1}')"
  local taps=()
  while read -r kind name rest; do
    grep -qxF "$kind $name" <<<"$keep" && continue
    case "$kind" in
    brew) grep -qxF "$name" <<<"$installed_formulae" || grep -qxF "${name##*/}" <<<"$installed_formulae" || continue ;;
    cask) grep -qxF "$name" <<<"$installed_casks" || grep -qxF "${name##*/}" <<<"$installed_casks" || continue ;;
    mas) grep -qxF "$name" <<<"$installed_mas" || continue ;;
    tap) grep -qxF "$name" <<<"$installed_taps" && taps+=("$name"); continue ;;
    esac
    echo "$kind $name${rest:+ $rest}"
  done < <(brewfile_entries "$file")
  local t
  for t in "${taps[@]}"; do echo "tap $t"; done
}

# Remove what brewfile_removals listed (read from stdin; feed it with < <(…),
# not a pipe, so its diag_* results reach the summary)
remove_brew_entries() {
  local kind name rest
  while read -r kind name rest; do
    case "$kind" in
    brew)
      # Homebrew refuses if another installed formula still needs it: then it stays
      if run_cmd brew uninstall --formula "$name" </dev/null; then diag_ok "Removed $name"
      else diag_skip "Kept $name (another installed formula needs it)"; fi ;;
    cask)
      if run_cmd brew uninstall --cask "$name" </dev/null; then diag_ok "Removed $name (app)"
      else diag_fail "Remove $name: brew uninstall --cask $name"; fi ;;
    mas)
      if run_cmd sudo mas uninstall "$name" </dev/null; then diag_ok "Removed $rest (App Store)"
      else diag_fail "Remove $rest: sudo mas uninstall $name"; fi ;;
    tap)
      if run_cmd brew untap "$name" </dev/null 2>/dev/null; then diag_ok "Untapped $name"
      else diag_skip "Kept tap $name (something installed still uses it)"; fi ;;
    esac
  done
}

# ─── --personal ─────────────────────────────────────────────────────────────

personal_install() {
  echo ""
  echo "Personal setup..."
  # Bible Study needs an App Store sign-in
  if run_cmd brew bundle --file="$DOTFILES_DIR/Brewfile.personal"; then
    diag_ok "Brewfile.personal installed (Bible Study, QMK, mail, Android SDK)"
  else
    diag_fail "Brewfile.personal (partial failure: Bible Study needs an App Store sign-in)"
  fi

  # CleanShot X (Setapp) takes over the native screenshot shortcuts
  set_screenshot_hotkeys 0
  # Carbon key codes: 19=2 20=3 21=4 23=5 17=T · modifiers: 256=⌘ 512=⇧ 2048=⌥ 4096=⌃
  cs_key() { run_cmd defaults write com.getcleanshot.app-setapp "LAVA$1" -data "$(printf '%s' "$2" | xxd -p | tr -d '\n')"; }
  cs_key takeFullscreen   '{"carbonKey":20,"carbonModifiers":768}'   # ⇧⌘3
  cs_key takeArea         '{"carbonKey":21,"carbonModifiers":768}'   # ⇧⌘4
  cs_key takeAllInOne     '{"carbonKey":23,"carbonModifiers":768}'   # ⇧⌘5
  cs_key takeOCR          '{"carbonKey":19,"carbonModifiers":768}'   # ⇧⌘2 capture text
  cs_key scrollingCapture '{"carbonKey":21,"carbonModifiers":2816}'  # ⌥⇧⌘4
  cs_key takeWindow       '{"carbonKey":23,"carbonModifiers":4352}'  # ⌃⌘5
  cs_key selfTimer        '{"carbonKey":17,"carbonModifiers":4352}'  # ⌃⌘T
  cs_key recordVideo      '{"carbonKey":20,"carbonModifiers":2304}'  # ⌥⌘3
  diag_ok "CleanShot X shortcuts (native screenshot shortcuts off)"

  # Proxyman: don't take over the system proxy when it launches
  run_cmd defaults write com.proxyman.NSProxy-setapp IsOverridenMacOSProxy -bool false

  add_login_items "${SETAPP_LOGIN_APPS[@]}"

  # aerc on macOS reads ~/Library/Preferences/aerc, not ~/.config/aerc.
  # (accounts.conf there is local only: it's gitignored, the repo is public.)
  if [ ! -e "$HOME/Library/Preferences/aerc" ]; then
    run_cmd ln -s "$HOME/.config/aerc" "$HOME/Library/Preferences/aerc"
  fi

  [ -d /Applications/Logos.app ] || diag_manual "Logos: install from logos.com"
  [ -d "$HOME/qmk_firmware" ] || diag_manual "QMK: run 'qmk setup' once to clone qmk_firmware"
}

# What personal_remove would do, one line each (for the confirmation list)
personal_remove_plan() {
  local app
  brewfile_removals "$DOTFILES_DIR/Brewfile.personal" "${ACTIVE_BREWFILES[@]}" | sed 's/^mas [0-9]* /mas /'
  screenshot_hotkeys_off && echo "settings: turn the native screenshot shortcuts ⇧⌘3/4/5 back on"
  for app in "${SETAPP_LOGIN_APPS[@]}"; do
    login_item_exists "$app" && echo "login item: $app"
  done
  [ -L "$HOME/Library/Preferences/aerc" ] && echo "link: ~/Library/Preferences/aerc"
  return 0
}

personal_remove() {
  local app
  echo ""
  echo "Removing personal setup..."
  remove_brew_entries < <(brewfile_removals "$DOTFILES_DIR/Brewfile.personal" "${ACTIVE_BREWFILES[@]}")
  if screenshot_hotkeys_off; then
    set_screenshot_hotkeys 1
    diag_ok "Native screenshot shortcuts ⇧⌘3/4/5 back on"
  fi
  for app in "${SETAPP_LOGIN_APPS[@]}"; do
    login_item_exists "$app" || continue
    run_cmd osascript -e "tell application \"System Events\" to delete login item \"$app\"" >/dev/null &&
      diag_ok "Removed login item: $app" || diag_fail "Remove login item: $app"
  done
  [ -L "$HOME/Library/Preferences/aerc" ] && run_cmd rm "$HOME/Library/Preferences/aerc"
  diag_manual "Personal leftovers kept (your data/apps): Logos, Setapp apps and their settings, ~/qmk_firmware, ~/.claude/skills/theology-sources"
}

# ─── --pentest ──────────────────────────────────────────────────────────────

pentest_install() {
  echo ""
  echo "Pentest setup..."
  # Wireshark's installer asks for your password
  if run_cmd brew bundle --file="$DOTFILES_DIR/Brewfile.pentest"; then
    diag_ok "Brewfile.pentest installed"
  else
    diag_fail "Brewfile.pentest (partial failure: Wireshark needs your password)"
  fi

  # Python tools, each isolated by uv. NetExec isn't on PyPI: pinned release tag.
  local tool
  for tool in "${PENTEST_UV_TOOLS[@]}"; do
    run_cmd uv_cmd tool install "$tool" >/dev/null 2>&1 || echo "  $tool may already be installed."
  done
  diag_ok "Pentest uv tools (impacket, NetExec, BloodHound CE, frida, objection)"

  pj ssh-setup && diag_ok "SSH shortcuts: ssh kali, ssh kali-socks, kz"

  pj pentestgpt && diag_ok "PentestGPT: pentestgpt-legacy, pentestgpt-agent (local Ollama)"

  if pgrep -xq firefox; then
    diag_manual "Pentest browser: quit Firefox, then run: just pentest-browser"
  else
    pj pentest-browser && diag_ok "Firefox 'pentest' profile (open with: pbrowser)"
  fi

  ask_default wl_choice "Download SecLists and rockyou.txt (~1.5 GB)? [y/N]:" "n"
  if [[ "$wl_choice" =~ ^[Yy]$ ]]; then
    pj wordlists && diag_ok "Wordlists in ~/.local/share/wordlists"
  else
    diag_skip "Wordlists (later: just wordlists)"
  fi

  if [ -d "$HOME/Engagements.sparsebundle" ]; then
    diag_ok "Engagement vault (already created)"
  elif $AUTO_YES || $DRY_RUN; then
    diag_manual "Engagement vault: just vault-create (asks for a new password)"
  else
    ask_default vault_choice "Create the encrypted engagement vault now (asks for a password)? [y/N]:" "n"
    if [[ "$vault_choice" =~ ^[Yy]$ ]]; then
      pj vault-create && diag_ok "Engagement vault created (~/engagements)"
    else
      diag_manual "Engagement vault: just vault-create"
    fi
  fi

  ask_default kali_choice "Build the Kali container image now (~12 GB, 10+ min)? [y/N]:" "n"
  if [[ "$kali_choice" =~ ^[Yy]$ ]]; then
    pj kali-build && diag_ok "Kali container image (just kali)"
  else
    diag_skip "Kali container (built on first: just kali)"
  fi

  diag_manual "Kali VM in UTM: just kali-vm (downloads the ~4 GB installer)"
  diag_manual "Burp: start it, then: just burp-ca. Caido: set its listener to 127.0.0.1:8081"
  diag_manual "Kali box: ./setup-kali.sh --pentest --remote, then from here: ssh kali"
}

# PentestGPT commands in ~/.local/bin that `just pentestgpt` linked
pentestgpt_links() {
  local c
  for c in "${PENTESTGPT_BINS[@]}"; do
    [ -L "$HOME/.local/bin/$c" ] && echo "$HOME/.local/bin/$c"
  done
  return 0
}

pentest_uv_installed() {
  local installed n
  installed="$(uv_cmd tool list 2>/dev/null | awk '/^[^- ]/ {print $1}')"
  for n in "${PENTEST_UV_NAMES[@]}"; do
    grep -qxF "$n" <<<"$installed" && echo "$n"
  done
  return 0
}

pentest_remove_plan() {
  local x
  brewfile_removals "$DOTFILES_DIR/Brewfile.pentest" "${ACTIVE_BREWFILES[@]}"
  for x in $(pentest_uv_installed); do echo "uv tool: $x"; done
  for x in $(pentestgpt_links); do echo "link: ~${x#"$HOME"}"; done
  return 0
}

pentest_remove() {
  local x
  echo ""
  echo "Removing pentest setup..."
  remove_brew_entries < <(brewfile_removals "$DOTFILES_DIR/Brewfile.pentest" "${ACTIVE_BREWFILES[@]}")
  for x in $(pentest_uv_installed); do
    run_cmd uv_cmd tool uninstall "$x" && diag_ok "Removed uv tool $x" || diag_fail "Remove uv tool $x"
  done
  for x in $(pentestgpt_links); do run_cmd rm "$x"; done
  diag_ok "PentestGPT commands unlinked (checkout kept: ~/projects/PentestGPT)"
  diag_manual "Pentest data kept: ~/projects/PentestGPT, wordlists, engagement vault, Kali image (docker rmi), Firefox 'pentest' profile, ssh kali config"
}

# ─── --update ───────────────────────────────────────────────────────────────

update_optional() {
  ACTIVE_BREWFILES=()
  $PERSONAL && ACTIVE_BREWFILES+=("$DOTFILES_DIR/Brewfile.personal")
  $PENTEST && ACTIVE_BREWFILES+=("$DOTFILES_DIR/Brewfile.pentest")

  echo ""
  echo "--- Update: personal $($PERSONAL && echo on || echo off), pentest $($PENTEST && echo on || echo off) ---"

  # Removals first: list them and ask before changing anything
  local plan=""
  $PERSONAL || plan+="$(personal_remove_plan | sed 's/^/  [personal] /')"$'\n'
  $PENTEST || plan+="$(pentest_remove_plan | sed 's/^/  [pentest]  /')"$'\n'
  plan="$(sed '/^[[:space:]]*$/d' <<<"$plan")"

  local go=true
  if [ -n "$plan" ]; then
    echo ""
    echo "Will remove (data such as checkouts, wordlists and the vault stays):"
    echo "$plan"
    # Only an explicit --yes skips this (not "accept defaults" at the start)
    if $DRY_RUN; then
      :
    elif ! $YES_FLAG; then
      printf "Remove these? [y/N]: "
      read -r rm_choice
      [[ "${rm_choice:-n}" =~ ^[Yy]$ ]] || go=false
    fi
  fi

  if $go; then
    $PERSONAL || personal_remove
    $PENTEST || pentest_remove
  else
    diag_skip "Removals (declined)"
  fi

  $PERSONAL && personal_install
  $PENTEST && pentest_install
  return 0
}
