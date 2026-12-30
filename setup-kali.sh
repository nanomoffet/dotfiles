#!/usr/bin/env bash
# setup-kali.sh: set up these dotfiles on Kali Linux (rolling).
#
#   ./setup-kali.sh [--yes] [--dry-run] [--skip-upgrade] [--no-languages]
#                   [--desktop] [--keyd] [--ghostty] [--pentest] [--remote]
#
#   --desktop  also install Kali's i3 desktop (kali-desktop-i3) with this
#              repo's i3/Polybar/picom/rofi/dunst/kitty configs: the Linux
#              counterpart of AeroSpace + SketchyBar. Xfce stays as a session.
#   --keyd     Caps Lock = Escape (tap) / Hyper (hold), like Karabiner: a
#              system service, installed to /etc/keyd/default.conf.
#   --ghostty  build Ghostty (not packaged by Kali) from its signed release
#              tarball into ~/.local, with Kali's GTK libraries and the Zig
#              version the release asks for (from mise). Takes a few minutes.
#   --pentest  the pentest workflow from the Mac (README: Pentesting): SecLists
#              and wordlists, asciinema, rlwrap, ~/engagements, and the Firefox
#              "pentest" profile when Firefox is installed.
#   --remote   reach this box from the Mac: Tailscale (its signed apt repo) and
#              OpenSSH, keys only, logins only from the tailnet, keys imported
#              from github.com/<user>.keys. Name the machine "kali" in Tailscale.
#
# Mirrors the macOS setup where that makes sense on Kali:
#   - Tools Kali packages come from apt (Kali's repos only: no Debian/Ubuntu
#     repos, no PPAs), so `sudo apt update && sudo apt full-upgrade` keeps
#     them patched.
#   - Tools Kali doesn't package (starship, atuin, zellij, yazi, gh, uv, ...)
#     come from mise, installed per user in ~/.local, without root.
#   - Claude Code comes from Anthropic's signed apt repo (stable channel, like
#     the Homebrew cask on macOS), so apt keeps it updated too.
#   - Configs are linked with GNU Stow, minus the macOS-only ones and the
#     personal mail/calendar configs (see `stow_ignore` in the justfile).
# Run it as your normal user; it uses sudo only for apt, chsh, --keyd and --remote.
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

YES=false DRY_RUN=false SKIP_UPGRADE=false NO_LANGUAGES=false DESKTOP=false KEYD=false GHOSTTY=false PENTEST=false REMOTE=false
for arg in "$@"; do
  case "$arg" in
  --yes | -y) YES=true ;;
  --dry-run) DRY_RUN=true ;;
  --skip-upgrade) SKIP_UPGRADE=true ;;
  --no-languages) NO_LANGUAGES=true ;;
  --desktop) DESKTOP=true ;;
  --keyd) KEYD=true ;;
  --ghostty) GHOSTTY=true ;;
  --pentest) PENTEST=true ;;
  --remote) REMOTE=true ;;
  -h | --help) sed -n '2,/^# Run it/p' "$0"; exit 0 ;;
  *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

ok=() skipped=() failed=()
run() { if $DRY_RUN; then echo "  [dry-run] $*"; else "$@"; fi; }
# when FLAG TEXT: print TEXT if FLAG is true; always succeeds (safe under set -e)
when() { if "$1"; then printf '%s' "$2"; fi; }
step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
confirm() { # confirm "question" → true for yes (default no)
  $YES && return 0
  local reply; read -r -p "$1 [y/N] " reply; [[ $reply =~ ^[Yy]$ ]]
}

# ─── Preflight ────────────────────────────────────────────────────────────────
if [[ $EUID -eq 0 ]]; then
  echo "Run this as your normal user, not root: it uses sudo for apt, and" >&2
  echo "everything else (configs, mise tools, fonts) belongs to your user." >&2
  exit 1
fi
. /etc/os-release
if [[ ${ID:-} != kali ]]; then
  echo "This is ${PRETTY_NAME:-an unknown OS}, not Kali." >&2
  confirm "Continue anyway (Debian-based systems mostly work)?" || exit 1
fi

# ─── apt: Kali-packaged tools ─────────────────────────────────────────────────
# Names are Kali/Debian's: bat runs as batcat, fd as fdfind (linked below).
APT_PACKAGES=(
  # base
  zsh git stow just curl ca-certificates unzip fontconfig build-essential
  command-not-found gitleaks gnupg
  # zsh plugins (fzf-tab isn't packaged: cloned below)
  zsh-antidote zsh-autosuggestions zsh-syntax-highlighting
  # CLI tools (macOS gets these from mise or Homebrew)
  fzf bat fd-find eza ripgrep zoxide git-delta btop jq sd duf du-dust glow
  lazygit neovim tree-sitter-cli
  # clipboard for the pbcopy/pbpaste shims, and fonts
  xclip wl-clipboard fonts-firacode
)
# --desktop: Kali's i3 desktop (i3, Polybar, picom, rofi, kitty, feh,
# flameshot, betterlockscreen, LightDM…) plus what this repo's configs use
$DESKTOP && APT_PACKAGES+=(kali-desktop-i3 autotiling dunst lxpolkit pulseaudio-utils)
$KEYD && APT_PACKAGES+=(keyd)
# --pentest: Kali's wordlists (rockyou.txt.gz; seclists in /usr/share/seclists),
# recording, line editing for listeners, certutil for Burp's CA, and netcat
# (traditional: `listen` uses -lvnp)
$PENTEST && APT_PACKAGES+=(seclists wordlists asciinema rlwrap libnss3-tools netcat-traditional)
$REMOTE && APT_PACKAGES+=(openssh-server)
# --ghostty: build dependencies from Ghostty's docs (Debian section)
if $GHOSTTY; then
  APT_PACKAGES+=(libgtk-4-dev libgtk4-layer-shell-dev libadwaita-1-dev gettext libxml2-utils pkgconf minisign)
  # Needed on Debian testing/unstable (Kali's base) for x86-64 builds only
  [[ $(dpkg --print-architecture) == amd64 ]] && APT_PACKAGES+=(gcc-multilib)
fi

step "apt: update$($SKIP_UPGRADE || echo ', full-upgrade'), install ${#APT_PACKAGES[@]} packages"
run sudo apt-get update
if ! $SKIP_UPGRADE; then
  # Kali is rolling: install onto an up-to-date system, never a stale one.
  if confirm "Run 'sudo apt full-upgrade' first (recommended on Kali)?"; then
    run sudo apt-get full-upgrade -y
  else
    skipped+=("apt full-upgrade")
  fi
fi
if run sudo apt-get install -y "${APT_PACKAGES[@]}"; then ok+=("apt packages$(when $DESKTOP ' + i3 desktop')"); else failed+=("apt packages"); fi

# ─── Claude Code (Anthropic's signed apt repo, stable channel) ───────────────
# Same channel as the claude-code Homebrew cask on macOS. Updates arrive with
# `sudo apt update && sudo apt full-upgrade`. The repo serves only claude-code,
# and its key is trusted for that repo alone (signed-by), not system-wide.
step "Claude Code"
cc_key=/etc/apt/keyrings/claude-code.asc
cc_fpr=31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE # from code.claude.com/docs/en/setup
if [[ $(command -v claude) == "$HOME/.local/bin/claude" ]]; then
  # Installed with the native installer already: don't add a second copy
  skipped+=("Claude Code (native install in ~/.local/bin)")
elif ! $DRY_RUN; then
  tmp=$(mktemp -d)
  # Exactly one primary key, and it must be Anthropic's release signing key
  if curl -fsSL https://downloads.claude.ai/keys/claude-code.asc -o "$tmp/key.asc" &&
    [[ $(GNUPGHOME="$tmp" gpg --show-keys --with-colons "$tmp/key.asc" 2>/dev/null |
      awk -F: '/^pub/{n++; getline; if ($1 == "fpr") print $10} END{if (n != 1) print "bad"}') == "$cc_fpr" ]]; then
    sudo install -d -m 0755 /etc/apt/keyrings
    sudo install -m 0644 "$tmp/key.asc" "$cc_key"
    echo "deb [signed-by=$cc_key] https://downloads.claude.ai/claude-code/apt/stable stable main" |
      sudo tee /etc/apt/sources.list.d/claude-code.list >/dev/null
    if sudo apt-get update -qq && sudo apt-get install -y claude-code; then
      ok+=("Claude Code $(claude --version 2>/dev/null | cut -d' ' -f1)")
    else
      failed+=("Claude Code (apt install)")
    fi
  else
    failed+=("Claude Code (signing key download or fingerprint check failed)")
  fi
  rm -rf "$tmp"
fi

# ─── Remote access (--remote): Tailscale + OpenSSH, tailnet only ────────────
if $REMOTE; then
  step "Remote access: Tailscale and SSH"
  # Tailscale's own signed repo. Kali maps to its Debian bullseye repo, as
  # Tailscale's install script does; the key is trusted for that repo only.
  ts_key=/usr/share/keyrings/tailscale-archive-keyring.gpg
  ts_fpr=2596A99EAAB33821893C0A79458CA832957F5868 # Tailscale package signing key
  if ! $DRY_RUN; then
    tmp=$(mktemp -d)
    if curl -fsSL https://pkgs.tailscale.com/stable/debian/bullseye.noarmor.gpg -o "$tmp/ts.gpg" &&
      [[ $(GNUPGHOME="$tmp" gpg --show-keys --with-colons "$tmp/ts.gpg" 2>/dev/null |
        awk -F: '/^pub/{n++; getline; if ($1 == "fpr") print $10} END{if (n != 1) print "bad"}') == "$ts_fpr" ]]; then
      sudo install -m 0644 "$tmp/ts.gpg" "$ts_key"
      echo "deb [signed-by=$ts_key] https://pkgs.tailscale.com/stable/debian bullseye main" |
        sudo tee /etc/apt/sources.list.d/tailscale.list >/dev/null
      if sudo apt-get update -qq && sudo apt-get install -y tailscale; then
        ok+=("Tailscale $(tailscale version 2>/dev/null | head -1)")
      else
        failed+=("Tailscale (apt install)")
      fi
    else
      failed+=("Tailscale (signing key download or fingerprint check failed)")
    fi
    rm -rf "$tmp"

    # sshd: keys only, no root, and only from Tailscale addresses (CGNAT range
    # and Tailscale's IPv6 prefix), so it isn't reachable from the LAN or VPNs
    sudo tee /etc/ssh/sshd_config.d/10-dotfiles.conf >/dev/null <<SSHD
# From ~/dotfiles/setup-kali.sh --remote
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
X11Forwarding no
AllowUsers $USER@100.64.0.0/10 $USER@fd7a:115c:a1e0::/48
SSHD
    # Public keys from GitHub (the Mac's key is one of them)
    gh_user=${GH_KEYS_USER:-nanomoffet}
    keys=$(curl -fsS "https://github.com/$gh_user.keys" | grep -E '^(ssh-(ed25519|rsa)|ecdsa-sha2-|sk-)' || true)
    if [[ -n $keys ]]; then
      install -d -m 700 "$HOME/.ssh"; touch "$HOME/.ssh/authorized_keys"; chmod 600 "$HOME/.ssh/authorized_keys"
      while IFS= read -r k; do grep -qxF "$k" "$HOME/.ssh/authorized_keys" || echo "$k" >>"$HOME/.ssh/authorized_keys"; done <<<"$keys"
      ok+=("SSH keys from github.com/$gh_user ($(wc -l <<<"$keys" | tr -d ' '))")
    else
      failed+=("SSH keys: none found at github.com/$gh_user.keys (add ~/.ssh/authorized_keys by hand)")
    fi
    if sudo sshd -t; then
      # Kali ships ssh disabled; enable it now that it only accepts the tailnet
      if sudo systemctl enable --now ssh >/dev/null 2>&1 && sudo systemctl reload ssh 2>/dev/null; then
        ok+=("sshd: keys only, tailnet only")
      else
        failed+=("sshd: config OK, but the service didn't start (systemctl status ssh)")
      fi
    else
      failed+=("sshd config check failed: see /etc/ssh/sshd_config.d/10-dotfiles.conf")
    fi
  fi
fi

# ─── keyd (system-wide, so copied rather than linked) ────────────────────────
if $KEYD; then
  step "keyd: Caps Lock = Escape / Hyper"
  if run sudo install -D -m 644 -o root -g root "$DOTFILES_DIR/etc/keyd/default.conf" /etc/keyd/default.conf &&
    # restart rather than `keyd reload`: Debian names the binary keyd.rvaiya
    run sudo systemctl enable keyd && run sudo systemctl restart keyd; then
    ok+=("keyd (Caps Lock: tap Escape, hold Hyper)")
  else
    failed+=("keyd")
  fi
fi

# ─── Pointer speed (system-wide Xorg config, copied rather than linked) ─────
if $DESKTOP; then
  step "Pointer speed: TrackPoint and touchpad"
  if run sudo install -D -m 644 -o root -g root "$DOTFILES_DIR/etc/X11/xorg.conf.d/40-pointer-speed.conf" /etc/X11/xorg.conf.d/40-pointer-speed.conf; then
    ok+=("pointer speed (applies at next login)")
  else
    failed+=("pointer speed")
  fi
fi

# ─── Debian name shims (in ~/.local/bin, which Kali's ~/.profile puts on PATH)
step "Shims: bat, fd, pbcopy, pbpaste in ~/.local/bin"
run mkdir -p "$HOME/.local/bin"
run ln -sfn /usr/bin/batcat "$HOME/.local/bin/bat"
run ln -sfn /usr/bin/fdfind "$HOME/.local/bin/fd"
run ln -sfn "$DOTFILES_DIR/.scripts/linux/pbcopy" "$HOME/.local/bin/pbcopy"
run ln -sfn "$DOTFILES_DIR/.scripts/linux/pbpaste" "$HOME/.local/bin/pbpaste"
ok+=("shims")

# ─── Link configs (back up whatever is in the way first) ─────────────────────
step "Link configs with Stow"
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
# The skipped list must match stow_ignore in the justfile
skip_re='^(aerospace|sketchybar|borders|karabiner|leader-key|svim|aerc|khal|vdirsyncer)$'
targets=(.zshrc .zshenv .gitconfig .scripts .xsessionrc)
for d in "$DOTFILES_DIR"/.config/*; do
  name=$(basename "$d"); [[ $name =~ $skip_re ]] || targets+=(".config/$name")
done
for t in "${targets[@]}"; do
  # A real file or folder (e.g. Kali's default ~/.zshrc) blocks Stow: move it aside.
  if [[ -e $HOME/$t && ! -L $HOME/$t ]]; then
    run mkdir -p "$backup/$(dirname "$t")"
    run mv "$HOME/$t" "$backup/$t"
    echo "  moved ~/$t to $backup/$t"
  fi
done
if (cd "$DOTFILES_DIR" && run just link); then ok+=("configs linked"); else failed+=("stow (run: just link)"); fi
[[ -d $backup ]] && ok+=("old files backed up in $backup")

# ─── fzf-tab (pinned, same version as Homebrew's on macOS) ───────────────────
step "fzf-tab"
fzf_tab="${XDG_DATA_HOME:-$HOME/.local/share}/fzf-tab"
if [[ -d $fzf_tab/.git ]]; then
  skipped+=("fzf-tab (already cloned)")
elif run git clone --quiet --depth 1 --branch v1.3.0 https://github.com/Aloxaf/fzf-tab "$fzf_tab"; then
  ok+=("fzf-tab v1.3.0")
else
  failed+=("fzf-tab")
fi

# ─── Nerd Font symbols (Fira Code from apt + icons, checksum-verified) ───────
step "Nerd Font symbols"
font_dir="$HOME/.local/share/fonts/NerdFontsSymbolsOnly"
if fc-list 2>/dev/null | grep -q "Symbols Nerd Font"; then
  skipped+=("Nerd Font symbols (installed)")
elif ! $DRY_RUN; then
  tmp=$(mktemp -d)
  base=https://github.com/ryanoasis/nerd-fonts/releases/latest/download
  if curl -fsSL -o "$tmp/NerdFontsSymbolsOnly.zip" "$base/NerdFontsSymbolsOnly.zip" &&
    curl -fsSL -o "$tmp/SHA-256.txt" "$base/SHA-256.txt" &&
    (cd "$tmp" && grep ' NerdFontsSymbolsOnly.zip$' SHA-256.txt | sha256sum -c --quiet -); then
    mkdir -p "$font_dir"
    unzip -oq "$tmp/NerdFontsSymbolsOnly.zip" -d "$font_dir"
    fc-cache -f "$font_dir" >/dev/null
    ok+=("Nerd Font symbols")
  else
    failed+=("Nerd Font symbols (download or checksum failed)")
  fi
  rm -rf "$tmp"
fi

# ─── mise: tools Kali doesn't package ────────────────────────────────────────
step "mise"
export PATH="$HOME/.local/bin:$PATH"
if ! command -v mise >/dev/null; then
  # mise's official installer: one binary into ~/.local/bin, no root
  if ! $DRY_RUN; then
    tmp=$(mktemp)
    curl -fsSL https://mise.run -o "$tmp" && sh "$tmp" && rm -f "$tmp"
  fi
fi
if $NO_LANGUAGES; then export MISE_DISABLE_TOOLS=node,python,go; fi
# Tools marked os = ["macos"] in .config/mise/config.toml come from apt here
if run mise install --yes; then ok+=("mise tools$(when $NO_LANGUAGES ' (no languages)')"); else failed+=("mise install"); fi

# ─── Ghostty (--ghostty): signed source release, built into ~/.local ────────
if $GHOSTTY; then
  step "Ghostty (build from source)"
  # Keep in step with the Ghostty version on the Mac (Homebrew cask)
  ghostty_version=1.4.0
  # Ghostty's release signing key, from ghostty.org/docs/install/build.
  # A PUBLIC minisign key (verifies downloads), not a secret: hence gitleaks:allow
  ghostty_key=RWQlAjJC23149WL2sEpT/l0QKy7hMIFhYdQOFy0Z7z7PbneUgvlsnYcV # gitleaks:allow
  have=$("$HOME/.local/bin/ghostty" +version 2>/dev/null | awk '/^Ghostty /{print $2; exit}' || true)
  mem_total_mb=$(($(awk '/^MemTotal:/{print $2}' /proc/meminfo) / 1024))
  if [[ $have == "$ghostty_version" ]]; then
    skipped+=("Ghostty $have (already built)")
  elif ((mem_total_mb < 4000)); then
    # Zig compiles each bundled C++ library in parallel; 2 GB runs out of memory
    failed+=("Ghostty: building needs about 4 GB of RAM, this machine has ${mem_total_mb} MB (kitty stays the terminal)")
  elif ! $DRY_RUN; then
    tmp=$(mktemp -d)
    url=https://release.files.ghostty.org/$ghostty_version/ghostty-$ghostty_version.tar.gz
    if curl -fsSL -o "$tmp/src.tar.gz" "$url" && curl -fsSL -o "$tmp/src.tar.gz.minisig" "$url.minisig" &&
      minisign -Vqm "$tmp/src.tar.gz" -P "$ghostty_key"; then
      tar -xzf "$tmp/src.tar.gz" -C "$tmp"
      src="$tmp/ghostty-$ghostty_version"
      # Each Ghostty release builds with one Zig version: read it from the source.
      # -Dversion-string: a tarball has no git history, so Ghostty would call
      # itself 1.x.y-dev on the tip channel. -Dinstalled-exe-path: the desktop
      # entry and D-Bus/systemd files must name ~/.local/bin/ghostty, which
      # systemd doesn't search, or launching from rofi/the menu fails.
      zig_version=$(sed -n 's/.*\.minimum_zig_version = "\(.*\)".*/\1/p' "$src/build.zig.zon")
      # Parallel C++ compiles can exhaust RAM (the kernel then kills clang):
      # one job per ~1.5 GB available, at most one per CPU
      mem_kb=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
      jobs=$((mem_kb / 1500000)); ((jobs < 1)) && jobs=1; ((jobs > $(nproc))) && jobs=$(nproc)
      echo "  Zig $zig_version (mise), building Ghostty $ghostty_version with $jobs jobs…"
      if (cd "$src" && mise exec "zig@$zig_version" -- zig build -j"$jobs" -p "$HOME/.local" -Doptimize=ReleaseFast \
        -Dversion-string="$ghostty_version" -Dinstalled-exe-path="$HOME/.local/bin/ghostty"); then
        ok+=("Ghostty $ghostty_version in ~/.local (Zig $zig_version)")
      else
        failed+=("Ghostty build (see the zig output above)")
      fi
    else
      failed+=("Ghostty (download or signature check failed)")
    fi
    rm -rf "$tmp"
  fi
fi

# ─── Post-install ─────────────────────────────────────────────────────────────
step "Post-install"
# --pentest: the engagement folder (engage <name>), and the Firefox profile
if $PENTEST; then
  run install -d -m 700 "$HOME/engagements" && ok+=("~/engagements (engage <name>)")
  if command -v firefox-esr >/dev/null || command -v firefox >/dev/null; then
    if (cd "$DOTFILES_DIR" && run just pentest-browser); then ok+=("Firefox 'pentest' profile (pbrowser)"); else skipped+=("Firefox pentest profile (later: just pentest-browser)"); fi
  else
    skipped+=("Firefox pentest profile (no Firefox; later: just pentest-browser)")
  fi
fi
# bat's Tokyo Night theme (bat and delta read the cache)
run batcat cache --build >/dev/null && ok+=("bat theme cache")
# Secret scanning before every commit in this repo
run git -C "$DOTFILES_DIR" config core.hooksPath .githooks && ok+=("gitleaks pre-commit hook")
# Neovim plugins at the versions in lazy-lock.json
if confirm "Install Neovim plugins now (downloads ~60 plugins)?"; then
  if (cd "$DOTFILES_DIR" && run just nvim-restore); then ok+=("Neovim plugins"); else failed+=("Neovim plugins (run: just nvim-restore)"); fi
else
  skipped+=("Neovim plugins (later: just nvim-restore)")
fi
# Start zsh once, so the first real terminal doesn't stop to clone the
# antidote plugins and build the init caches
if run env ZELLIJ_NO_AUTOSTART=1 TERM=xterm-256color zsh -i -c exit >/dev/null 2>&1; then ok+=("zsh plugins and caches"); else failed+=("first zsh start (open a terminal to see why)"); fi
# Kali's default shell is already zsh; only change it if it isn't
zsh_path=$(command -v zsh || true)
if [[ -n $zsh_path && $(getent passwd "$USER" | cut -d: -f7) != "$zsh_path" ]]; then
  run chsh -s "$zsh_path" && ok+=("login shell: zsh")
fi

# ─── Summary ──────────────────────────────────────────────────────────────────
step "Done"
for x in "${ok[@]}"; do printf '  \033[32m✓\033[0m %s\n' "$x"; done
for x in "${skipped[@]}"; do printf '  \033[33m–\033[0m %s\n' "$x"; done
for x in "${failed[@]}"; do printf '  \033[31m✗\033[0m %s\n' "$x"; done
cat <<'EOF'

Next:
  - Open a new terminal (or `exec zsh`).
  - Terminal font: set QTerminal (or your terminal) to "Fira Code"; icons come
    from the Nerd Font symbols, through font fallback.
  - Don't use kali-tweaks' shell/prompt settings: they edit ~/.zshrc, which is
    now this repo's file.
  - Claude Code: run `claude` and sign in (opens the browser, or prints a
    link to open on another device).
  - Keep Kali patched: sudo apt update && sudo apt full-upgrade
EOF
if $REMOTE; then
  cat <<'EOF'
  - Tailscale: sudo tailscale up --hostname=kali   (sign in with the link it
    prints). Then from the Mac: ssh kali, or kz for its Zellij session.
EOF
fi
if $DESKTOP; then
  cat <<'EOF'
  - i3 desktop: log out, pick "i3" from the session menu at the login screen
    (Xfce stays there as a fallback). Super+Enter terminal, Super+D apps,
    Super+Space leader keys; the full key map is at the top of
    ~/.config/i3/config.
EOF
fi
[[ ${#failed[@]} -eq 0 ]]
