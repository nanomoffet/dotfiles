#!/usr/bin/env bash
set -uo pipefail

# ---------------------------------------------------------------------------
# Resolve the directory this script lives in (i.e. the repo root)
# ---------------------------------------------------------------------------
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# Flag parsing:  ./setup.sh [--dry-run] [--yes|-y] [--pentest] [--personal]
#   --pentest   also install the pentest tools and workflow (Brewfile.pentest,
#               uv tools, SSH to the Kali box, browser profile; README: Pentesting)
#   --personal  also install my personal tools and settings (Brewfile.personal:
#               Bible study, QMK, mail, Android SDK; Setapp app settings;
#               README: Personal)
# ---------------------------------------------------------------------------
DRY_RUN=false
AUTO_YES=false
PENTEST=false
PERSONAL=false
for arg in "$@"; do
  case "$arg" in
  --dry-run) DRY_RUN=true ;;
  --yes | -y) AUTO_YES=true ;;
  --pentest) PENTEST=true ;;
  --personal) PERSONAL=true ;;
  esac
done

# If --yes was not passed, offer to enable it interactively
if ! $AUTO_YES && ! $DRY_RUN; then
  echo ""
  printf "Accept all default selections automatically? [y/N]: "
  read -r auto_choice
  if [[ "${auto_choice:-n}" =~ ^[Yy]$ ]]; then
    AUTO_YES=true
  fi
fi

# Diagnostics tracking
declare -a DIAG_OK=()
declare -a DIAG_SKIP=()
declare -a DIAG_FAIL=()
declare -a DIAG_MANUAL=()

diag_ok() { DIAG_OK+=("$1"); }
diag_skip() { DIAG_SKIP+=("$1"); }
diag_fail() { DIAG_FAIL+=("$1"); }
diag_manual() { DIAG_MANUAL+=("$1"); }

run_cmd() {
  if $DRY_RUN; then
    echo "  [dry-run] $*"
  else
    "$@"
  fi
}

# Prompt helper: ask_default VARNAME "prompt text" "default_value"
# In --yes, --dry-run, or AUTO_YES mode the default is used without prompting.
ask_default() {
  local _var="$1" _prompt="$2" _default="$3"
  if $DRY_RUN || $AUTO_YES; then
    printf '%s %s\n' "$_prompt" "(auto: $_default)"
    eval "$_var=\$_default"
  else
    printf '%s ' "$_prompt"
    read -r _reply
    eval "$_var=\${_reply:-\$_default}"
  fi
}

echo "------------------------------"
echo "Dotfiles directory: $DOTFILES_DIR"
$DRY_RUN && echo "*** DRY-RUN MODE — no changes will be made ***"
$AUTO_YES && echo "*** AUTO-YES MODE — all prompts will use defaults ***"
echo "Elevating privileges..."

if ! $DRY_RUN; then
  sudo -v
  # Keep sudo alive for the duration of the script
  while true; do
    sudo -n true
    sleep 60
    kill -0 "$$" || exit
  done 2>/dev/null &
fi

###############################################################################
# Xcode Command Line Tools                                                    #
###############################################################################

if ! xcode-select -p &>/dev/null; then
  echo "Installing Xcode Command Line Tools..."
  run_cmd xcode-select --install
  if ! $DRY_RUN; then
    echo "Waiting for Xcode CLT installation to complete..."
    until xcode-select -p &>/dev/null; do sleep 5; done
  fi
  diag_ok "Xcode CLT installed"
else
  echo "Xcode Command Line Tools are already installed."
  diag_ok "Xcode CLT (already present)"
fi

###############################################################################
# macOS Settings                                                              #
###############################################################################

echo "Applying macOS settings..."

# --- Input ---

# Disable smart quotes
run_cmd defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false

# Disable smart dashes
run_cmd defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# Disable autocorrect
run_cmd defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# Disable auto-capitalisation
run_cmd defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false

# Disable "natural" scrolling
run_cmd defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# Enable full keyboard access for all controls (e.g. Tab in modal dialogs)
run_cmd defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Blazingly fast keyboard repeat rate
run_cmd defaults write NSGlobalDomain KeyRepeat -int 1
run_cmd defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Trackpad: enable tap to click (both built-in and Bluetooth trackpads)
run_cmd defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
run_cmd defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
run_cmd defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
run_cmd defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# --- Power ---

# Normal sleep timers. Lungo (Setapp) is the one tool that keeps the Mac awake
# on demand, so nothing else should disable sleep.
#   battery: display 5 min, system 10 min · power: display 10 min, system 30 min
run_cmd sudo pmset -b displaysleep 5 sleep 10
run_cmd sudo pmset -c displaysleep 10 sleep 30
run_cmd sudo pmset -a disksleep 0

# Disable hibernation (speeds up entering sleep mode)
run_cmd sudo pmset -a hibernatemode 0

# --- Dock ---

run_cmd defaults write com.apple.dock tilesize -int 32
run_cmd defaults write com.apple.dock autohide -bool true
run_cmd defaults write com.apple.dock autohide-delay -float 0
run_cmd defaults write com.apple.dock autohide-time-modifier -float 0
# Group windows by app in Mission Control (recommended for AeroSpace)
run_cmd defaults write com.apple.dock expose-group-apps -bool true

# --- Spaces (AeroSpace recommended) ---

# Disable "Displays have separate Spaces" — recommended by AeroSpace docs
# for better stability and fewer focus bugs with multi-monitor setups
run_cmd defaults write com.apple.spaces spans-displays -bool true

# --- Menu Bar ---

run_cmd defaults write NSGlobalDomain _HIHideMenuBar -bool true

# --- Finder ---

run_cmd defaults write com.apple.finder AppleShowAllFiles -bool true
run_cmd defaults write NSGlobalDomain AppleShowAllExtensions -bool true
run_cmd defaults write com.apple.finder ShowPathbar -bool true
run_cmd defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
run_cmd defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
run_cmd defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
run_cmd defaults write com.apple.finder WarnOnEmptyTrash -bool false
run_cmd chflags nohidden ~/Library

# --- Dialogs ---

# Expand save panel by default
run_cmd defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
run_cmd defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
run_cmd defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
run_cmd defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# --- Screenshots ---

SCREENSHOT_DIR="$HOME/Screenshots"
echo ""
echo "Where should screenshots be saved?"
echo "  1) ~/Screenshots  (default)"
echo "  2) ~/Desktop"
echo "  3) ~/Documents/Screenshots"
ask_default ss_choice "Choose [1/2/3]:" "1"
case "${ss_choice:-1}" in
2) SCREENSHOT_DIR="$HOME/Desktop" ;;
3) SCREENSHOT_DIR="$HOME/Documents/Screenshots" ;;
*) SCREENSHOT_DIR="$HOME/Screenshots" ;;
esac
run_cmd mkdir -p "$SCREENSHOT_DIR"
run_cmd defaults write com.apple.screencapture location -string "$SCREENSHOT_DIR"

echo ""
echo "Screenshot format?"
echo "  1) png  (default, lossless)"
echo "  2) jpg  (smaller files)"
ask_default ss_fmt "Choose [1/2]:" "1"
case "${ss_fmt:-1}" in
2) run_cmd defaults write com.apple.screencapture type -string "jpg" ;;
*) run_cmd defaults write com.apple.screencapture type -string "png" ;;
esac

# Disable screenshot shadow
run_cmd defaults write com.apple.screencapture disable-shadow -bool true

# --- Window Management ---

# Drag windows from anywhere with Ctrl+Cmd+click
run_cmd defaults write -g NSWindowShouldDragOnGesture -bool true

# --- Gatekeeper ---

# Disable Gatekeeper quarantine "are you sure?" dialog for downloaded apps
run_cmd defaults delete com.apple.LaunchServices LSQuarantine 2>/dev/null || true  # keep the "downloaded from the internet" check on

# --- Keyboard Shortcuts (Symbolic Hot Keys) ---
# Disable built-in shortcuts that other apps take over.
# Reference: com.apple.symbolichotkeys AppleSymbolicHotKeys
#   ID  64     – Spotlight search (⌘Space)
#   ID  164    – Show Notification Center
#   IDs 28–31  – Screenshots ⇧⌘3 / ⌃⇧⌘3 / ⇧⌘4 / ⌃⇧⌘4  (CleanShot X uses these)
#   ID  184    – Screenshot & recording toolbar ⇧⌘5  (CleanShot X uses this)
# The screenshot ones only with --personal, where CleanShot X (Setapp) takes them.

for hk_id in 64 164; do
  run_cmd defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
    -dict-add "$hk_id" '{ enabled = 0; }'
done
# Screenshot shortcuts need their key values kept, or macOS may restore them.
if $PERSONAL; then
  for hk in "28 51 20 1179648" "29 51 20 1441792" "30 52 21 1179648" "31 52 21 1441792" "184 53 23 1179648"; do
    read -r hk_id p1 p2 p3 <<<"$hk"
    run_cmd defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
      -dict-add "$hk_id" "{ enabled = 0; value = { parameters = ($p1, $p2, $p3); type = standard; }; }"
  done
fi
run_cmd /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true

# --- Media Keys ---

# Prevent Music app from hijacking media keys (modern launchctl syntax)
run_cmd launchctl disable "gui/$(id -u)/com.apple.rcd" 2>/dev/null || true

# --- Apply changes ---

run_cmd killall Dock 2>/dev/null || true
run_cmd killall Finder 2>/dev/null || true
run_cmd killall SystemUIServer 2>/dev/null || true

diag_ok "macOS settings applied"
echo "macOS settings applied."

###############################################################################
# Security & Privacy                                                          #
###############################################################################

echo ""
echo "--- Security & Privacy ---"

# Enable firewall
if ! $DRY_RUN; then
  fw_status=$(/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null || echo "")
  if [[ "$fw_status" != *"enabled"* ]]; then
    echo "Enabling macOS firewall..."
    run_cmd sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
    diag_ok "Firewall enabled"
  else
    echo "Firewall is already enabled."
    diag_ok "Firewall (already enabled)"
  fi
else
  echo "  [dry-run] sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on"
fi

# FileVault
fv_status=""
if ! $DRY_RUN; then
  fv_status=$(fdesetup status 2>/dev/null || echo "")
fi
if [[ "$fv_status" == *"FileVault is Off"* ]]; then
  echo ""
  ask_default fv_choice "FileVault disk encryption is OFF. Enable it now? [y/N]:" "n"
  if [[ "${fv_choice}" =~ ^[Yy]$ ]]; then
    run_cmd sudo fdesetup enable
    diag_ok "FileVault enabled"
  else
    diag_manual "FileVault is OFF — enable via System Settings > Privacy & Security"
  fi
elif ! $DRY_RUN; then
  echo "FileVault is already enabled."
  diag_ok "FileVault (already enabled)"
else
  echo "  [dry-run] fdesetup enable"
fi

###############################################################################
# Homebrew                                                                    #
###############################################################################

if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  if ! $DRY_RUN; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  else
    echo "  [dry-run] install homebrew"
  fi
fi

# Add Homebrew to PATH — Apple Silicon (/opt/homebrew) or Intel (/usr/local)
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

if ! command -v brew &>/dev/null; then
  echo "ERROR: Homebrew installation failed or brew is not in PATH."
  echo "       Please install Homebrew manually and re-run this script."
  diag_fail "Homebrew"
  exit 1
fi

diag_ok "Homebrew"
echo "Homebrew is ready."

###############################################################################
# Bash Upgrade (required for associative arrays used later in this script)    #
###############################################################################

echo ""
echo "Checking Bash version..."

BASH_MAJOR="${BASH_VERSINFO[0]}"
if [ "$BASH_MAJOR" -lt 4 ]; then
  echo "  Current Bash is v${BASH_VERSION} — upgrading via Homebrew..."
  run_cmd brew install bash
  # Re-exec this script under the newly-installed Bash, preserving arguments.
  BREW_BASH="$(brew --prefix)/bin/bash"
  if [ -x "$BREW_BASH" ]; then
    echo "  Re-launching script with $BREW_BASH..."
    exec "$BREW_BASH" "$0" "$@"
  else
    echo "  Warning: Homebrew bash not found at $BREW_BASH after install."
    diag_fail "Bash upgrade"
  fi
else
  echo "  Bash v${BASH_VERSION} — OK."
  diag_ok "Bash ≥ 4"
fi

###############################################################################
# Brewfile                                                                    #
###############################################################################

echo "Running Brewfile..."
run_cmd brew update || echo "Warning: brew update failed — continuing anyway."

if [ -f "$DOTFILES_DIR/Brewfile" ]; then
  if run_cmd brew bundle --file="$DOTFILES_DIR/Brewfile"; then
    diag_ok "Brewfile installed"
  else
    echo "Warning: Some Brewfile entries failed to install — continuing anyway."
    diag_fail "Brewfile (partial failure)"
  fi
else
  echo "Warning: No Brewfile found at $DOTFILES_DIR/Brewfile. Skipping brew bundle."
  diag_skip "Brewfile (not found)"
fi

# Pentest tools: only with --pentest (Wireshark's installer asks for your password)
if $PENTEST; then
  if run_cmd brew bundle --file="$DOTFILES_DIR/Brewfile.pentest"; then
    diag_ok "Brewfile.pentest installed"
  else
    diag_fail "Brewfile.pentest (partial failure: Wireshark needs your password)"
  fi
fi

# Personal tools: only with --personal (Bible Study needs an App Store sign-in)
if $PERSONAL; then
  if run_cmd brew bundle --file="$DOTFILES_DIR/Brewfile.personal"; then
    diag_ok "Brewfile.personal installed (Bible Study, QMK, mail, Android SDK)"
  else
    diag_fail "Brewfile.personal (partial failure: Bible Study needs an App Store sign-in)"
  fi
  [ -d /Applications/Logos.app ] || diag_manual "Logos: install from logos.com"
  [ -d "$HOME/qmk_firmware" ] || diag_manual "QMK: run 'qmk setup' once to clone qmk_firmware"
else
  diag_skip "Personal tools: Bible study, QMK, mail, Android SDK (./setup.sh --personal)"
fi

###############################################################################
# Set Homebrew zsh as default shell                                           #
###############################################################################

echo ""
BREW_PREFIX="$(brew --prefix)"
BREW_ZSH="$BREW_PREFIX/bin/zsh"
if [ -x "$BREW_ZSH" ]; then
  if ! grep -qF "$BREW_ZSH" /etc/shells 2>/dev/null; then
    echo "Registering $BREW_ZSH in /etc/shells..."
    run_cmd sudo sh -c "echo '$BREW_ZSH' >> /etc/shells"
  fi
  if [ "$SHELL" != "$BREW_ZSH" ]; then
    echo "Switching default shell to Homebrew zsh ($BREW_ZSH)..."
    run_cmd sudo chsh -s "$BREW_ZSH" "$USER"
    diag_ok "Default shell → $BREW_ZSH"
  else
    echo "Default shell is already $BREW_ZSH."
    diag_ok "Default shell (already Homebrew zsh)"
  fi
else
  echo "Homebrew zsh not found at $BREW_ZSH — skipping shell switch."
  diag_skip "Default shell switch (zsh not found)"
fi

###############################################################################
# SSH & Git Identity                                                          #
###############################################################################

echo ""
echo "--- SSH & Git Identity ---"

SSH_KEY="$HOME/.ssh/id_ed25519"
if [ ! -f "$SSH_KEY" ]; then
  ask_default ssh_choice "No SSH key found. Generate one now? [Y/n]:" "y"
  if [[ "${ssh_choice}" =~ ^[Yy]$ ]]; then
    ask_default ssh_email "Email for SSH key:" "user@example.com"
    run_cmd ssh-keygen -t ed25519 -C "$ssh_email" -f "$SSH_KEY" -N ""
    if ! $DRY_RUN; then eval "$(ssh-agent -s)"; else echo "  [dry-run] eval ssh-agent"; fi
    # Add to macOS keychain
    mkdir -p "$HOME/.ssh"
    if ! $DRY_RUN; then
      cat >"$HOME/.ssh/config" <<'SSHEOF'
Host *
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
SSHEOF
      ssh-add --apple-use-keychain "$SSH_KEY" 2>/dev/null || ssh-add -K "$SSH_KEY" 2>/dev/null || true
    fi
    diag_ok "SSH key generated & added to keychain"
    echo ""
    echo "  ╔══════════════════════════════════════════════════════════════╗"
    echo "  ║  Your public key (add to GitHub/GitLab):                   ║"
    echo "  ╚══════════════════════════════════════════════════════════════╝"
    $DRY_RUN || cat "$SSH_KEY.pub"
    echo ""
  else
    diag_skip "SSH key generation"
  fi
else
  echo "SSH key already exists at $SSH_KEY."
  diag_ok "SSH key (already present)"
fi

# Git global config
echo ""
GIT_NAME=$(git config --global user.name 2>/dev/null || echo "")
GIT_EMAIL=$(git config --global user.email 2>/dev/null || echo "")

if [ -z "$GIT_NAME" ]; then
  ask_default GIT_NAME "Git user.name:" "Your Name"
  run_cmd git config --global user.name "$GIT_NAME"
fi

if [ -z "$GIT_EMAIL" ]; then
  ask_default GIT_EMAIL "Git user.email:" "you@example.com"
  run_cmd git config --global user.email "$GIT_EMAIL"
fi

# Set sensible git defaults
run_cmd git config --global init.defaultBranch main
run_cmd git config --global core.pager delta
run_cmd git config --global interactive.diffFilter "delta --color-only"
run_cmd git config --global delta.navigate true
run_cmd git config --global merge.conflictstyle diff3
run_cmd git config --global diff.colorMoved default

diag_ok "Git global config"

###############################################################################
# SketchyBar — app font (SbarLua and helpers are built after configs are      #
# copied; see "SketchyBar — build helpers & install SbarLua" below)           #
###############################################################################
echo ""
echo "--- SketchyBar font ---"
# sketchybar-app-font
APP_FONT="$HOME/Library/Fonts/sketchybar-app-font.ttf"
if [ ! -f "$APP_FONT" ]; then
  echo "Downloading sketchybar-app-font..."
  run_cmd curl -L https://github.com/kvndrsslr/sketchybar-app-font/releases/download/v2.0.5/sketchybar-app-font.ttf -o "$APP_FONT"
  diag_ok "sketchybar-app-font installed"
else
  echo "sketchybar-app-font is already installed."
  diag_ok "sketchybar-app-font (already present)"
fi

###############################################################################
# Link config files from repo into $HOME (GNU Stow)                           #
###############################################################################
# Every app folder becomes ONE symlink to its folder in the repo
# (~/.config/nvim → ~/dotfiles/.config/nvim), so whatever an app writes there,
# such as a new Neovim plugin file or an updated lazy-lock.json, lands in the
# repo. Real files or folders already in the way are moved to
# ~/.local/state/dotfiles-backup/<date>/. Local-only files the repo
# git-ignores (gh's hosts.yml login file) are copied into the repo folder
# first so they keep working. Add a new app's config later with
# `just adopt <name>` (see justfile). .stow-local-ignore lists the repo files
# that are not linked (README, setup.sh, Brewfile, …).

echo ""
echo "Linking config files into home directory (stow)..."

# ~/.config must be a real folder; if it were missing, Stow would link all of
# ~/.config into the repo and every app's files would end up there.
mkdir -p "$HOME/.config"

DOTFILES_REAL="$(cd "$DOTFILES_DIR" && pwd -P)"
STOW_BACKUP="$HOME/.local/state/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
# The Linux desktop configs (i3 and friends) are only for setup-kali.sh.
# This list must match stow_ignore in the justfile.
STOW_IGNORE=()
for x in i3 polybar picom rofi dunst kitty '\.xsessionrc'; do STOW_IGNORE+=("--ignore=$x"); done
STOW_EMPTY="$(mktemp -d)"; mkdir -p "$STOW_EMPTY/.config"
STOW_TARGETS="$(stow -n -v -d "$DOTFILES_DIR" -t "$STOW_EMPTY" "${STOW_IGNORE[@]}" . 2>&1 | sed -n 's/^LINK: \([^ ]*\) =>.*/\1/p')"
rm -rf "$STOW_EMPTY"

while IFS= read -r t; do
  [ -n "$t" ] || continue
  dest="$HOME/$t"; src="$DOTFILES_DIR/$t"
  [ "$(readlink -f "$dest" 2>/dev/null)" = "$DOTFILES_REAL/$t" ] && continue  # already linked
  [ -e "$dest" ] || [ -L "$dest" ] || continue                                 # nothing in the way
  if $DRY_RUN; then echo "  [dry-run] back up $dest → $STOW_BACKUP/$t"; continue; fi
  if [ -d "$dest" ] && [ ! -L "$dest" ]; then
    (cd "$dest" && find . -type f ! -name .DS_Store) | while IFS= read -r f; do
      f="${f#./}"
      if [ ! -e "$src/$f" ] && git -C "$DOTFILES_DIR" check-ignore -q "$t/$f"; then
        mkdir -p "$(dirname "$src/$f")" && cp -p "$dest/$f" "$src/$f" && echo "  Kept local file $t/$f"
      fi
    done
  fi
  mkdir -p "$(dirname "$STOW_BACKUP/$t")"
  mv "$dest" "$STOW_BACKUP/$t" && echo "  Backed up $dest → $STOW_BACKUP/$t"
done <<< "$STOW_TARGETS"

if run_cmd stow --restow -d "$DOTFILES_DIR" -t "$HOME" "${STOW_IGNORE[@]}" .; then
  diag_ok "Dotfiles linked with stow ($(echo "$STOW_TARGETS" | grep -c .) links)"
else
  diag_fail "stow failed — run: cd $DOTFILES_DIR && stow -v ."
fi

# aerc (--personal) on macOS reads ~/Library/Preferences/aerc, not ~/.config/aerc.
# (accounts.conf there is local only: it's gitignored, the repo is public.)
if $PERSONAL && [ ! -e "$HOME/Library/Preferences/aerc" ]; then
  run_cmd ln -s "$HOME/.config/aerc" "$HOME/Library/Preferences/aerc"
fi

# Helper: copy a file or folder into place (used where a symlink won't do).
copy_item() {
  local src="$1" dest="$2"
  if $DRY_RUN; then echo "  [dry-run] copy $src → $dest"; return; fi
  [ -e "$dest" ] && diff -rq "$src" "$dest" >/dev/null 2>&1 && return
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"; cp -R "$src" "$dest"
  echo "  Copied $src → $dest"
}

# --- Wallpaper ---

if [ -f "$DOTFILES_DIR/wallpaper.jpg" ]; then
  if ! $DRY_RUN; then
    osascript -e "tell application \"Finder\" to set desktop picture to POSIX file \"$DOTFILES_DIR/wallpaper.jpg\"" 2>/dev/null || true
  fi
  echo "  Desktop wallpaper set."
fi

echo "Config files linked."

###############################################################################
# Zellij Plugins                                                              #
###############################################################################

echo ""
echo "--- Zellij Plugins ---"

ZELLIJ_PLUGINS_DIR="$HOME/.config/zellij/plugins"
run_cmd mkdir -p "$ZELLIJ_PLUGINS_DIR"

# zsm — zoxide session manager
ZSM_VERSION="v0.4.1"
if [ ! -f "$ZELLIJ_PLUGINS_DIR/zsm.wasm" ]; then
  echo "  Downloading zsm ${ZSM_VERSION}..."
  run_cmd curl -sSL -o "$ZELLIJ_PLUGINS_DIR/zsm.wasm" \
    "https://github.com/liam-mackie/zsm/releases/download/${ZSM_VERSION}/zsm.wasm"
  diag_ok "zsm plugin downloaded"
else
  echo "  zsm.wasm already exists — skipping download."
  diag_ok "zsm plugin (already present)"
fi

# zellij-autolock
ZELLIJ_AUTOLOCK_WASM="$ZELLIJ_PLUGINS_DIR/zellij-autolock.wasm"
if [ ! -f "$ZELLIJ_AUTOLOCK_WASM" ]; then
  echo "  Downloading zellij-autolock plugin..."
  if run_cmd curl -fsSL -o "$ZELLIJ_AUTOLOCK_WASM" \
    "https://github.com/fresh2dev/zellij-autolock/releases/latest/download/zellij-autolock.wasm"; then
    diag_ok "zellij-autolock plugin downloaded"
  else
    diag_fail "zellij-autolock plugin download failed"
  fi
else
  echo "  zellij-autolock.wasm already exists — skipping download."
  diag_ok "zellij-autolock plugin (already present)"
fi

# zjstatus — customisable bottom status bar
ZJSTATUS_VERSION="v0.22.0"
ZJSTATUS_WASM="$ZELLIJ_PLUGINS_DIR/zjstatus.wasm"
if [ ! -f "$ZJSTATUS_WASM" ]; then
  echo "  Downloading zjstatus ${ZJSTATUS_VERSION}..."
  if run_cmd curl -fsSL -o "$ZJSTATUS_WASM" \
    "https://github.com/dj95/zjstatus/releases/download/${ZJSTATUS_VERSION}/zjstatus.wasm"; then
    diag_ok "zjstatus plugin downloaded"
  else
    diag_fail "zjstatus plugin download failed"
  fi
else
  echo "  zjstatus.wasm already exists — skipping download."
  diag_ok "zjstatus plugin (already present)"
fi

# zellij-forgot — floating keybind cheatsheet
ZELLIJ_FORGOT_VERSION="0.4.2"
ZELLIJ_FORGOT_WASM="$ZELLIJ_PLUGINS_DIR/zellij_forgot.wasm"
if [ ! -f "$ZELLIJ_FORGOT_WASM" ]; then
  echo "  Downloading zellij-forgot ${ZELLIJ_FORGOT_VERSION}..."
  if run_cmd curl -fsSL -L -o "$ZELLIJ_FORGOT_WASM" \
    "https://github.com/karimould/zellij-forgot/releases/download/${ZELLIJ_FORGOT_VERSION}/zellij_forgot.wasm"; then
    diag_ok "zellij-forgot plugin downloaded"
  else
    diag_fail "zellij-forgot plugin download failed"
  fi
else
  echo "  zellij_forgot.wasm already exists — skipping download."
  diag_ok "zellij-forgot plugin (already present)"
fi

###############################################################################
# zellij-bar-theme-config (zellij-tab-config)                                 #
###############################################################################

echo ""
echo "--- zellij-tab-config ---"

ZELLIJ_TAB_CONFIG_BIN="$HOME/.local/bin/zellij-tab-config"
if [ ! -f "$ZELLIJ_TAB_CONFIG_BIN" ]; then
  if command -v cargo &>/dev/null; then
    echo "  Building zellij-tab-config from source..."
    if ! $DRY_RUN; then
      ZTMP="$(mktemp -d)"
      git clone --depth 1 https://github.com/allisonhere/zellij-bar-theme-config "$ZTMP/repo" 2>/dev/null
      cargo build --release --manifest-path "$ZTMP/repo/zellij-tab-config/Cargo.toml"
      mkdir -p "$HOME/.local/bin"
      cp "$ZTMP/repo/zellij-tab-config/target/release/zellij-tab-config" "$ZELLIJ_TAB_CONFIG_BIN"
      chmod +x "$ZELLIJ_TAB_CONFIG_BIN"
      rm -rf "$ZTMP"
      diag_ok "zellij-tab-config installed"
    else
      echo "  [dry-run] git clone + cargo build --release zellij-tab-config"
      echo "  [dry-run] cp zellij-tab-config → $ZELLIJ_TAB_CONFIG_BIN"
    fi
  else
    echo "  cargo not found — skipping zellij-tab-config build."
    diag_fail "zellij-tab-config (cargo not found)"
  fi
else
  echo "  zellij-tab-config already installed at $ZELLIJ_TAB_CONFIG_BIN — skipping."
  diag_ok "zellij-tab-config (already present)"
fi

###############################################################################
# Zsh plugins (antidote) — the list lives in ~/.config/zsh/plugins.txt        #
###############################################################################

echo ""
echo "Installing zsh plugins (antidote)..."

ANTIDOTE="$(brew --prefix)/opt/antidote/share/antidote/antidote.zsh"
[ -f "$ANTIDOTE" ] || run_cmd brew install antidote || echo "Warning: brew install antidote failed."

if $DRY_RUN; then
  echo "  [dry-run] antidote bundle < ~/.config/zsh/plugins.txt"
elif [ -f "$ANTIDOTE" ] && zsh -c "source '$ANTIDOTE' && mkdir -p ~/.cache/antidote && antidote bundle < ~/.config/zsh/plugins.txt > ~/.cache/antidote/plugins.zsh"; then
  echo "  Plugins cloned; the shell loads them from ~/.cache/antidote/plugins.zsh."
  diag_ok "Zsh plugins (antidote)"
else
  diag_fail "antidote could not install the zsh plugins"
fi

echo "Zsh plugin setup complete."

###############################################################################
# bat theme — Tokyo Night lives in ~/.config/bat/themes (delta uses it too)   #
###############################################################################

if $DRY_RUN; then
  echo "  [dry-run] bat cache --build"
elif command -v bat >/dev/null && bat cache --build >/dev/null; then
  diag_ok "bat theme cache"
else
  diag_fail "bat cache --build failed (is bat installed by mise?)"
fi

###############################################################################
# Font Verification                                                           #
###############################################################################

echo ""
echo "Verifying font installation..."

# Each entry maps a human-readable name to a filename pattern found in
# ~/Library/Fonts after the corresponding Homebrew cask is installed.
#   Cask                          → file pattern
#   font-fira-code-nerd-font      → FiraCodeNerdFont
#   font-fira-mono-nerd-font      → FiraMonoNerdFont
#   font-monaspace                → Monaspace
#   font-noto-color-emoji         → NotoColorEmoji
#   font-symbols-only-nerd-font   → SymbolsNerdFont
declare -A EXPECTED_FONTS=(
  ["FiraCode Nerd Font"]="FiraCodeNerdFont"
  ["FiraMono Nerd Font"]="FiraMonoNerdFont"
  ["Monaspace"]="Monaspace"
  ["Noto Color Emoji"]="NotoColorEmoji"
  ["Symbols Nerd Font"]="SymbolsNerdFont"
)

FONT_DIR="$HOME/Library/Fonts"
FONTS_MISSING=false

for name in "${!EXPECTED_FONTS[@]}"; do
  pattern="${EXPECTED_FONTS[$name]}"
  if $DRY_RUN; then
    echo "  [dry-run] check $name ($pattern*)"
    continue
  fi
  if compgen -G "$FONT_DIR/${pattern}*" >/dev/null 2>&1; then
    echo "  ✓  $name"
  else
    echo "  ✗  $name — not found (expected ${pattern}* in $FONT_DIR)"
    FONTS_MISSING=true
  fi
done

if $FONTS_MISSING; then
  echo ""
  echo "  Attempting to install missing fonts via Homebrew..."
  run_cmd brew bundle --file="$DOTFILES_DIR/Brewfile" --no-upgrade || true

  # Re-check after install attempt
  STILL_MISSING=false
  for name in "${!EXPECTED_FONTS[@]}"; do
    pattern="${EXPECTED_FONTS[$name]}"
    if ! compgen -G "$FONT_DIR/${pattern}*" >/dev/null 2>&1; then
      echo "  ✗  $name — still missing after install attempt"
      STILL_MISSING=true
    fi
  done

  if $STILL_MISSING; then
    diag_fail "Some fonts are still missing — install manually or re-run 'brew bundle'"
  else
    diag_ok "Fonts installed (recovered)"
    echo "  All expected fonts are now installed."
  fi
else
  diag_ok "Fonts verified"
  echo "  All expected fonts are installed."
fi

###############################################################################
# Development Environment Bootstrap                                           #
###############################################################################

echo ""
echo "--- Development Environment ---"

# Create GOPATH directory
run_cmd mkdir -p "$HOME/go"

# Mise — the one runtime/version manager (Node, Python, Go, Java, and most CLI
# tools listed in .config/mise/config.toml). Replaces fnm, nvm and pyenv.
if command -v mise &>/dev/null; then
  echo ""
  ask_default mise_choice "Run 'mise install' to install configured runtimes and tools? [Y/n]:" "y"
  if [[ "${mise_choice}" =~ ^[Yy]$ ]]; then
    run_cmd mise install --yes || { diag_fail "mise install"; }
    diag_ok "mise runtimes installed"
  else
    diag_skip "mise install"
  fi
else
  diag_skip "mise not found"
fi

# uv tools — standalone Python CLIs (replaces pipx)
if command -v uv &>/dev/null || command -v mise &>/dev/null; then
  UV_CMD="uv"
  command -v uv &>/dev/null || UV_CMD="mise exec uv -- uv"
  echo ""
  echo "Install Python CLI tools with uv?"
  echo "  black, ruff, httpie, poetry, harlequin (postgres + mysql)"
  ask_default uv_choice "Install all? [Y/n]:" "y"
  if [[ "${uv_choice}" =~ ^[Yy]$ ]]; then
    for tool in black ruff httpie poetry 'harlequin[postgres,mysql]'; do
      run_cmd $UV_CMD tool install "$tool" 2>/dev/null || echo "  $tool may already be installed."
    done
    diag_ok "uv tools installed"
  else
    diag_skip "uv tools"
  fi
else
  diag_skip "uv not found"
fi

# numi-cli — natural-language calculator used by the Alfred "n" workflow.
# Same steps as the official installer (https://s.numi.app/cli), into ~/.local/bin.
NUMI_CLI="$HOME/.local/bin/numi-cli"
if [ ! -x "$NUMI_CLI" ]; then
  NUMI_ARCH=$([ "$(uname -m)" = arm64 ] && echo aarch64 || echo x86_64)
  NUMI_URL="https://files.numi.app/cli/latest/numi-cli-${NUMI_ARCH}-apple-darwin.tar.gz"
  echo "  Installing numi-cli..."
  if ! $DRY_RUN; then
    mkdir -p "$HOME/.local/bin"
    if curl -fsSL "$NUMI_URL" | tar -xzof - -C "$HOME/.local/bin" numi-cli; then
      diag_ok "numi-cli installed"
    else
      diag_fail "numi-cli download failed"
    fi
  else
    echo "  [dry-run] curl $NUMI_URL | tar -x numi-cli → ~/.local/bin"
  fi
else
  diag_ok "numi-cli (already present)"
fi

###############################################################################
# GitHub Personal Access Token                                                #
###############################################################################

echo ""
echo "--- GitHub Personal Access Token ---"

if ! command -v gh &>/dev/null; then
  echo "  GitHub CLI (gh) not found — skipping PAT setup."
  diag_skip "GitHub PAT (gh not installed)"
else
  # Authenticate if not already signed in
  if ! gh auth status &>/dev/null; then
    echo "  GitHub CLI is not authenticated."
    ask_default gh_auth_choice "  Authenticate with GitHub now? [Y/n]:" "y"
    if [[ "${gh_auth_choice}" =~ ^[Yy]$ ]]; then
      if ! $DRY_RUN; then
        gh auth login --web --git-protocol https
      else
        echo "  [dry-run] gh auth login --web --git-protocol https"
      fi
    else
      diag_skip "GitHub PAT (auth skipped)"
    fi
  else
    echo "  GitHub CLI is already authenticated."
  fi

  # GitHub token: never written to disk or exported. mise runs `gh auth token`
  # when it needs one (github.credential_command in .config/mise/config.toml).
  if $DRY_RUN || gh auth status &>/dev/null; then
    if $DRY_RUN || [ -n "$(gh auth token 2>/dev/null)" ]; then
      echo "  mise will read a GitHub token from gh's keychain login when it needs one."
      diag_ok "GitHub token for mise (gh auth token)"
    else
      echo "  Could not read a token from gh — check 'gh auth status'."
      diag_fail "GitHub token for mise (gh auth token failed)"
    fi
  fi
fi

###############################################################################
# AeroSpace — recommended macOS settings                                      #
###############################################################################

echo ""
echo "--- AeroSpace macOS recommendations ---"

# These are the macOS defaults recommended by the AeroSpace documentation
# for best stability and performance with the tiling window manager.

# 1. "Displays have separate Spaces" = OFF  (already set above via spans-displays)
echo "  ✓ Displays have separate Spaces: OFF (set above)"

# 2. "Group windows by application" in Mission Control = ON  (already set above)
echo "  ✓ Group windows by application: ON (set above)"

# 3. Dock position — AeroSpace recommends bottom so hidden workspace window
#    slivers are obscured by the Dock.
echo ""
echo "  AeroSpace recommends placing the Dock at the bottom."
echo "    1) bottom  (AeroSpace recommended)"
echo "    2) left"
echo "    3) right"
ask_default dock_pos "  Choose [1/2/3]:" "1"
case "${dock_pos:-1}" in
2) run_cmd defaults write com.apple.dock orientation left ;;
3) run_cmd defaults write com.apple.dock orientation right ;;
*) run_cmd defaults write com.apple.dock orientation bottom ;;
esac
run_cmd killall Dock 2>/dev/null || true
diag_ok "Dock position set"

# 4. Reduce motion (makes Space switching faster if user ever triggers it)
echo ""
ask_default motion_choice "  Enable 'Reduce motion' for faster animations? [y/N]:" "n"
if [[ "${motion_choice}" =~ ^[Yy]$ ]]; then
  run_cmd sudo defaults write com.apple.universalaccess reduceMotion -bool true
  diag_ok "Reduce motion enabled (AeroSpace recommendation)"
fi

diag_ok "AeroSpace macOS settings reviewed"

###############################################################################
# App Permissions & Login Items                                               #
###############################################################################

echo ""
echo "--- Login Items & Accessibility ---"

# Register login items for services that should auto-start
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
run_cmd mkdir -p "$LAUNCH_AGENTS_DIR"

# AeroSpace config already has start-at-login = true, so it handles itself.
echo "  AeroSpace: managed by its own start-at-login config."

# SketchyBar — ensure it starts at login via brew services
if command -v sketchybar &>/dev/null; then
  run_cmd brew services start sketchybar 2>/dev/null || true
  diag_ok "sketchybar login item"
  echo "  SketchyBar: registered via brew services."
fi

# JankyBorders — ensure it starts at login via brew services
if brew list borders &>/dev/null 2>&1; then
  run_cmd brew services start borders 2>/dev/null || true
  diag_ok "borders login item"
  echo "  JankyBorders: registered via brew services."
fi

# Login items for menu-bar apps (only those that are installed). Setapp apps
# (--personal) live in /Applications/Setapp and must be installed from Setapp first.
LOGIN_APPS=("Alfred 6" "Tailscale")
$PERSONAL && LOGIN_APPS+=("CleanShot X" "Lungo" "Bartender" "PixelSnap")
for app in "${LOGIN_APPS[@]}"; do
  app_path=""
  for dir in /Applications/Setapp /Applications; do
    [ -d "$dir/$app.app" ] && { app_path="$dir/$app.app"; break; }
  done
  if [ -z "$app_path" ]; then
    diag_skip "Login item: $app (not installed)"
    continue
  fi
  if ! $DRY_RUN; then
    if osascript -e 'tell application "System Events" to get the name of every login item' 2>/dev/null | grep -q "$app"; then
      diag_ok "Login item: $app (already set)"
    else
      osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"$app_path\", hidden:true}" >/dev/null &&
        diag_ok "Login item: $app" || diag_fail "Login item: $app"
    fi
  else
    echo "  [dry-run] add login item $app_path"
  fi
done

###############################################################################
# App preferences (non-sensitive)                                             #
###############################################################################
# Carbon key codes: 19=2 20=3 21=4 23=5 17=T · modifiers: 256=⌘ 512=⇧ 2048=⌥ 4096=⌃
echo ""
echo "--- App preferences ---"

# Setapp apps (--personal)
if $PERSONAL; then
# CleanShot X: same keys as the native macOS screenshot shortcuts it replaces
cs_key() { run_cmd defaults write com.getcleanshot.app-setapp "LAVA$1" -data "$(printf '%s' "$2" | xxd -p | tr -d '\n')"; }
cs_key takeFullscreen   '{"carbonKey":20,"carbonModifiers":768}'   # ⇧⌘3
cs_key takeArea         '{"carbonKey":21,"carbonModifiers":768}'   # ⇧⌘4
cs_key takeAllInOne     '{"carbonKey":23,"carbonModifiers":768}'   # ⇧⌘5
cs_key takeOCR          '{"carbonKey":19,"carbonModifiers":768}'   # ⇧⌘2 capture text
cs_key scrollingCapture '{"carbonKey":21,"carbonModifiers":2816}'  # ⌥⇧⌘4
cs_key takeWindow       '{"carbonKey":23,"carbonModifiers":4352}'  # ⌃⌘5
cs_key selfTimer        '{"carbonKey":17,"carbonModifiers":4352}'  # ⌃⌘T
cs_key recordVideo      '{"carbonKey":20,"carbonModifiers":2304}'  # ⌥⌘3
diag_ok "CleanShot X shortcuts"

# Proxyman: don't take over the system proxy when it launches
run_cmd defaults write com.proxyman.NSProxy-setapp IsOverridenMacOSProxy -bool false
else
  diag_skip "Setapp app settings: CleanShot X, Proxyman, login items (./setup.sh --personal)"
fi

# Alfred: ⌥Space opens Alfred, ⇧⌘V opens clipboard history, Numi workflow ("n").
# Alfred keeps hotkeys in a per-Mac folder that exists after its first launch.
ALFRED_DIR="$HOME/Library/Application Support/Alfred"
ALFRED_HASH=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["localhash"])' "$ALFRED_DIR/prefs.json" 2>/dev/null || echo "")
if [ -n "$ALFRED_HASH" ]; then
  ALFRED_LOCAL="$ALFRED_DIR/Alfred.alfredpreferences/preferences/local/$ALFRED_HASH"
  if ! $DRY_RUN; then
    mkdir -p "$ALFRED_LOCAL/hotkey" "$ALFRED_LOCAL/features/clipboard"
    HK="$ALFRED_LOCAL/hotkey/prefs.plist"
    [ -f "$HK" ] || plutil -create xml1 "$HK"
    plutil -replace default -json '{"key":49,"mod":524288,"string":""}' "$HK"
    CB="$ALFRED_LOCAL/features/clipboard/prefs.plist"
    [ -f "$CB" ] || plutil -create xml1 "$CB"
    plutil -replace enabled -bool true "$CB"
    plutil -replace hotkey -integer 9 "$CB"
    plutil -replace hotmod -integer 1179648 "$CB"
    plutil -replace hotstring -string V "$CB"
    WF="$ALFRED_DIR/Alfred.alfredpreferences/workflows/user.workflow.746BB7E2-B7FD-4E36-836A-E0014979873A"
    mkdir -p "$WF" && cp -R "$DOTFILES_DIR/alfred/workflows/numi/." "$WF/"
  fi
  diag_ok "Alfred hotkeys + Numi workflow"
else
  diag_manual "Open Alfred once, then re-run setup.sh to apply its hotkeys and the Numi workflow"
fi

# Leader Key: read its config from the dotfiles (~/.config/leader-key).
# The Hyper+Space shortcut must be recorded once in its settings (see README).
run_cmd defaults write com.brnbw.Leader-Key configDir -string "$HOME/.config/leader-key"
run_cmd defaults write com.brnbw.Leader-Key SUEnableAutomaticChecks -bool true
diag_manual "Leader Key: Settings → Shortcut → press Hyper+Space; tick Launch at login"

# SketchyVim: Vim keys in text fields (config in ~/.config/svim)
if command -v svim &>/dev/null; then
  run_cmd brew services start felixkratz/formulae/svim
  diag_manual "Grant Accessibility to $(readlink -f "$(command -v svim)" 2>/dev/null || echo svim), then: brew services restart svim"
fi

# Neovim: install plugins at the versions pinned in lazy-lock.json
if command -v nvim &>/dev/null; then
  if run_cmd nvim --headless "+Lazy! restore" +qa; then diag_ok "Neovim plugins (lazy-lock.json)"; else diag_fail "nvim Lazy restore"; fi
fi

# Dotfiles repo: refuse commits that contain secrets (gitleaks pre-commit hook)
run_cmd git -C "$DOTFILES_DIR" config core.hooksPath .githooks
command -v gitleaks &>/dev/null && diag_ok "gitleaks pre-commit hook" || diag_fail "gitleaks missing (brew install gitleaks)"

# Accessibility reminders
echo ""
echo "  ╔══════════════════════════════════════════════════════════════╗"
echo "  ║  MANUAL STEP: Grant Accessibility permissions              ║"
echo "  ║  System Settings → Privacy & Security → Accessibility      ║"
echo "  ║  Enable access for:                                        ║"
echo "  ║    • AeroSpace                                             ║"
echo "  ║    • sketchybar                                            ║"
echo "  ║    • borders (JankyBorders)                                ║"
echo "  ║    • svim (SketchyVim)                                     ║"
echo "  ╚══════════════════════════════════════════════════════════════╝"
diag_manual "Grant Accessibility permissions for AeroSpace, sketchybar, borders, svim"

###############################################################################
# SketchyBar — build helpers & install SbarLua                                #
###############################################################################

echo ""
echo "--- SketchyBar setup ---"

SKETCHYBAR_CONFIG="$HOME/.config/sketchybar"

if command -v sketchybar &>/dev/null && [ -d "$SKETCHYBAR_CONFIG" ]; then
  # Build and install SbarLua module from source.
  # Always rebuild to ensure the .so matches the installed Lua version
  # (e.g. Homebrew may upgrade Lua 5.4 → 5.5, breaking an older .so).
  echo "  Building SbarLua from source..."
  if ! $DRY_RUN; then
    rm -rf /tmp/SbarLua
    git clone https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua 2>/dev/null
    (cd /tmp/SbarLua && make install) && diag_ok "SbarLua installed" || diag_fail "SbarLua build failed"
    rm -rf /tmp/SbarLua
  else
    echo "  [dry-run] git clone SbarLua && make install"
  fi

  # Build the C helper binaries (event providers & menus)
  echo "  Building sketchybar helpers..."
  if ! $DRY_RUN; then
    (cd "$SKETCHYBAR_CONFIG/helpers" && make) && diag_ok "sketchybar helpers built" || diag_fail "sketchybar helpers build failed"
  else
    echo "  [dry-run] cd $SKETCHYBAR_CONFIG/helpers && make"
  fi

  # Strip quarantine flags so macOS Gatekeeper doesn't block the helper binaries
  echo "  Removing quarantine flags from sketchybar helper binaries..."
  if ! $DRY_RUN; then
    find "$SKETCHYBAR_CONFIG/helpers" -type f -perm +111 ! -name "*.sh" -exec xattr -d com.apple.quarantine {} \; 2>/dev/null
    diag_ok "sketchybar quarantine flags removed"
  else
    echo "  [dry-run] xattr -d com.apple.quarantine on helper binaries"
  fi
else
  echo "  sketchybar not installed or config not found — skipping."
  diag_skip "sketchybar helpers"
fi

###############################################################################
# Pentest (--pentest): workflow around the Brewfile.pentest tools             #
###############################################################################

if $PENTEST; then
  echo ""
  echo "Pentest setup..."
  pj() { run_cmd just --justfile "$DOTFILES_DIR/justfile" "$@"; }
  # Python tools, each isolated by uv. NetExec isn't on PyPI: pinned release tag.
  UV_CMD="uv"
  command -v uv &>/dev/null || UV_CMD="mise exec uv -- uv"
  for tool in impacket bloodhound-ce frida-tools objection 'git+https://github.com/Pennyw0rth/NetExec@v1.6.0'; do
    run_cmd $UV_CMD tool install "$tool" >/dev/null 2>&1 || echo "  $tool may already be installed."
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
else
  diag_skip "Pentest tools and workflow (./setup.sh --pentest)"
fi

###############################################################################
# Start Services                                                              #
###############################################################################

echo ""
echo "Starting services..."

# AeroSpace
run_cmd open -a AeroSpace 2>/dev/null || echo "  AeroSpace not found — skipping."

# SketchyBar (may already be running from login items step)
run_cmd brew services restart sketchybar 2>/dev/null && diag_ok "sketchybar started" || diag_skip "sketchybar"

# JankyBorders (may already be running from login items step)
run_cmd brew services restart borders 2>/dev/null && diag_ok "borders started" || diag_skip "borders"

# Starship — confirm it will load on next shell launch (init is in .zshrc)
if command -v starship &>/dev/null; then
  echo "  Starship is installed and will initialise via .zshrc."
  diag_ok "Starship (will init via .zshrc)"
else
  echo "  Starship not found — skipping."
  diag_skip "Starship"
fi

###############################################################################
# Post-Setup Diagnostic Summary                                               #
###############################################################################

echo ""
echo "╔══════════════════════════════════════════════════════════════════════╗"
echo "║                       SETUP SUMMARY                               ║"
echo "╚══════════════════════════════════════════════════════════════════════╝"

if [ ${#DIAG_OK[@]} -gt 0 ]; then
  echo ""
  echo "  ✅  Succeeded:"
  for item in "${DIAG_OK[@]}"; do
    echo "      • $item"
  done
fi

if [ ${#DIAG_SKIP[@]} -gt 0 ]; then
  echo ""
  echo "  ⏭   Skipped:"
  for item in "${DIAG_SKIP[@]}"; do
    echo "      • $item"
  done
fi

if [ ${#DIAG_FAIL[@]} -gt 0 ]; then
  echo ""
  echo "  ❌  Failed:"
  for item in "${DIAG_FAIL[@]}"; do
    echo "      • $item"
  done
fi

if [ ${#DIAG_MANUAL[@]} -gt 0 ]; then
  echo ""
  echo "  🔧  Manual steps required:"
  for item in "${DIAG_MANUAL[@]}"; do
    echo "      • $item"
  done
fi

echo ""
echo "------------------------------"
echo "Setup complete. Open a new terminal window for all changes to take effect."
