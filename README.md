# dotfiles

My macOS setup: a keyboard-first workflow built around AeroSpace (tiling windows), SketchyBar (status bar), Ghostty + zellij (terminal), Neovim (LazyVim) and Alfred.

## Quick start

```sh
git clone git@github.com:nanomoffet/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh --dry-run   # show every step without changing anything
./setup.sh             # interactive; add --yes to accept every default
./setup.sh --pentest   # also the pentest tools and workflow (see Pentesting)
./setup.sh --personal  # also my personal tools and settings (see Personal)
./setup.sh --update --personal  # change an existing Mac to exactly these sets (see below)
```

`setup.sh` can be run again safely. It skips anything already in place, and before linking a config over an existing one it moves the old one to `~/.local/state/dotfiles-backup/<date>/`. It ends with a summary of what succeeded, what it skipped, and what you still need to do by hand.

**Changing the optional sets later:** `./setup.sh --update` with the flags you want now (none, `--personal`, `--pentest`, or both). It installs those sets and removes the others, and skips the rest of setup (no macOS settings or prompts again). Before removing anything it lists what goes and asks; only an explicit `--yes` skips that, and `--dry-run` just shows it. Removed: what setup installed for the set (Homebrew and App Store entries, uv tools, links, login items, the screenshot-shortcut change). Kept: your data and things setup doesn't own: the PentestGPT checkout, wordlists, the engagement vault, the Kali image, the Firefox pentest profile, Logos, Setapp apps, `~/qmk_firmware`. A formula another installed tool still needs stays. The steps live in [`setup-optional.sh`](setup-optional.sh).

What it does, in order:

1. **macOS settings:** keyboard repeat, trackpad, Dock, Finder, menu bar auto-hide, sleep timers, and turning off built-in shortcuts that other apps take over (⌘Space, Notification Center, and with `--personal` the screenshot shortcuts ⇧⌘3/4/5, which CleanShot X takes).
2. **Security:** turns on the firewall and offers to turn on FileVault.
3. **Homebrew:** installs everything in [`Brewfile`](Brewfile); with `--pentest` also [`Brewfile.pentest`](Brewfile.pentest), with `--personal` also [`Brewfile.personal`](Brewfile.personal).
4. **Shell:** Oh My Zsh, Homebrew zsh as the default shell, zsh plugins via antidote (listed in `.config/zsh/plugins.txt`).
5. **Git and SSH:** an SSH key if missing, git identity, delta as the pager.
6. **Configs:** links `.zshrc`, `.zshenv`, `.scripts` and each `.config/*` folder into `~` with GNU Stow (see [Editing configs](#editing-configs-stow)), and sets the wallpaper.
7. **Zellij plugins:** zsm, zellij-autolock, zjstatus, zellij-forgot and zellij-tab-config.
8. **Runtimes:** `mise install` for Node, Python, Go, Java and CLI tools; `uv tool install` for Python CLIs; `numi-cli`.
9. **GitHub:** `gh auth login`. No `GITHUB_TOKEN` is exported or written to disk: mise asks `gh auth token` when it needs one (`github.credential_command` in `.config/mise/config.toml`).
10. **Login items and app settings:**
    - Login items for the menu bar apps (the Setapp ones with `--personal`).
    - CleanShot X shortcuts (`--personal`).
    - Proxyman's proxy setting.
    - Alfred hotkeys and the Numi workflow.
    - Leader Key's config folder; SketchyVim's background service.
    - Neovim plugins at the versions in `lazy-lock.json`.
    - The gitleaks pre-commit hook for this repo.
11. **Services:** SketchyBar, borders and AeroSpace.

**Manual steps afterwards:**
- Grant Accessibility permission to AeroSpace, SketchyBar, borders, Karabiner-Elements, Homerow, Alfred, CleanShot X and `svim` (SketchyVim: add `/opt/homebrew/Cellar/svim/<version>/bin/svim` with the + button, then `brew services restart svim`; repeat after svim upgrades).
- Leader Key: open its settings, click **Shortcut** and press Hyper+Space (Caps Lock+Space). It ignores shortcuts set from scripts.
- iStat Menus: allow notifications and set their style to **Persistent** (System Settings → Notifications → iStat Menus), or its alerts won't show.
- With `--personal`: install the [Setapp](#setapp-apps) apps from Setapp.
- Sign in to the App Store (needed for `mas`), Tailscale and Alfred's Powerpack.
- If Alfred hadn't been opened yet when `setup.sh` ran, open it once and run `setup.sh` again to apply its hotkeys.
- Set Nitro PDF Pro as the default PDF app: Finder → Get Info on any PDF → Open With → Change All. macOS doesn't allow scripts to change this.

## Repo layout

| Path | What it is |
|---|---|
| `Brewfile` | Homebrew formulas, casks, Mac App Store apps and Go tools |
| `Brewfile.personal`, `Brewfile.pentest` | The optional sets (`--personal`, `--pentest`) |
| `setup.sh` | Bootstrap script (see above) |
| `setup-optional.sh` | Install and remove steps for the optional sets, and `--update`; sourced by `setup.sh` |
| `.zshrc`, `.config/zsh/config.d/*.zsh` | Shell config, split into numbered files: core, variables, plugins, aliases, completions, tools, keybindings |
| `.zshenv` | Kept empty: it runs for every zsh, scripts included |
| `.config/aerospace` | Tiling window manager bindings and workspaces |
| `.config/sketchybar` | Lua status bar config, plus C helpers for the CPU and network widgets |
| `.config/borders` | Coloured border around the focused window |
| `.config/karabiner` | Hyper key and app hotkeys |
| `.config/ghostty` | Terminal |
| `.config/zellij` | Terminal multiplexer layouts and plugins |
| `.config/leader-key` | Leader Key sequences (Hyper+Space, then keys) |
| `.config/svim` | SketchyVim: vimrc, apps it skips, SketchyBar mode script |
| `.config/nvim` | LazyVim config and plugin lockfile |
| `.config/mise` | Global tool and runtime versions |
| `.config/starship.toml` | Prompt |
| `.config/yazi`, `.config/btop`, `.config/gh`, `.config/gh-dash` | File manager, system monitor, GitHub CLI and its dashboard |
| `alfred/workflows/numi` | Alfred workflow: `n <expression>` calculates with numi-cli |
| `.scripts` | Helper scripts: PR approve/close |
| `justfile` | Dotfiles chores: `just check`, `just adopt <app>`, `just link`, `just nvim-restore` |
| `.stow-local-ignore` | Repo files Stow doesn't link into `~` |
| `.githooks/pre-commit` | gitleaks secret scan before every commit |

**Kept out of the repo (see `.gitignore`):** gh's `hosts.yml`, 1Password config, mail config, Karabiner's automatic backups, built SketchyBar binaries, npm's update-check cache, and anything containing tokens or work account details.

## Keyboard shortcuts

**Hyper key (Karabiner):** Caps Lock held = ⌃⌥⇧⌘, tapped alone = Escape. Hyper+T Ghostty · Hyper+F Firefox · Hyper+L Logos.

**AeroSpace (windows)**

| Keys | Action |
|---|---|
| ⌃⌘ H/J/K/L | Focus left/down/up/right (not ⌥: those keys belong to Zellij) |
| ⌥⇧ H/J/K/L | Move window |
| ⌥⌘ H/J/K/L | Join with the neighbouring window |
| ⌃⌥ H/J/K/L | Resize |
| ⌥ 1–7 | Switch workspace: 1 dev, 2 web, 3 mail, 4 docs, 5 slack, 6 teams, 7 call |
| ⌥⇧ 1–7 | Send window to workspace and follow it |
| ⌥ X | Previous workspace |
| ⌃⌘ F / ⌥⇧ F | Fullscreen / macOS native fullscreen |
| ⌥⇧ Space | Toggle floating/tiling |
| ⌃⌥ A / ⌃⌥ D | Accordion / tiles layout |
| ⌥⌘ Enter / ⌥⌘ Space | Open Ghostty / Finder |
| ⌃⌥⌘ R / ⌃⌥⇧ R | Reload AeroSpace / SketchyBar |

**Everything else**

| Keys | Action |
|---|---|
| ⌥ Space | Alfred |
| ⇧⌘ V | Alfred clipboard history |
| Alfred `n 5 km in miles` | Numi calculation (↩ copy, ⌘↩ copy and paste) |
| ⇧⌘ 3 / 4 / 5 | CleanShot: full screen / area / all-in-one (includes recording) |
| ⇧⌘ 2 | CleanShot: capture text (OCR) |
| ⌥⇧⌘ 4 | CleanShot: scrolling capture |
| ⌃⌘ 5 / ⌃⌘ T / ⌥⌘ 3 | CleanShot: window / self-timer / record screen |
| Ctrl-R (shell) | atuin history search |
| Tab (shell) | fzf-tab fuzzy completion |

## Installed tools

Where things come from:

| Source | What it installs |
|---|---|
| **mise** (`.config/mise/config.toml`) | Runtimes and most everyday CLIs |
| **Homebrew** (`Brewfile`) | Apps, fonts, libraries, and tools mise doesn't cover |
| **uv** | Standalone Python CLIs |
| **Setapp** | Paid Mac apps |

### Shell & terminal
| Tool | Purpose | Usage |
|---|---|---|
| Ghostty | Main terminal (GPU, native UI) | Hyper+T or ⌥⌘Enter |
| zellij | Multiplexer; auto-starts in every shell | `zellij`; plugins: zsm (sessions by zoxide dir), zjstatus, autolock, forgot (keybind cheatsheet) |
| zsh + Oh My Zsh + antidote | Shell and plugin manager | Add a plugin: one line in `.config/zsh/plugins.txt`, open a new shell |
| zsh-autosuggestions / -syntax-highlighting / -history-substring-search | Fish-style typing help | Automatic |
| starship | Prompt | `.config/starship.toml` |
| atuin | Searchable, synced shell history | Ctrl-R; `atuin stats` |
| fzf, fzf-tab | Fuzzy finder; fuzzy Tab completion | Ctrl-T files, Alt-C dirs, Tab anywhere |
| zoxide | Smart `cd` | `z proj`, `zi` (interactive) |
| bash | Modern bash (setup.sh needs ≥ 4) | — |

### Files, search & text
| Tool | Purpose | Usage |
|---|---|---|
| eza | `ls` with icons/git | `eza -la --git` |
| bat, bat-extras | `cat` with highlighting; `batgrep`, `batman` | `bat file` |
| fd | Fast `find` | `fd pattern` |
| ripgrep | Fast `grep` | `rg pattern` |
| ast-grep | Structural code search and rewrite | `sg -p 'console.log($A)'` |
| sd | Simple find & replace | `sd old new file` |
| yazi | Terminal file manager | `yazi` |
| aerc | Terminal email: Gmail, and Proton through Proton Mail Bridge; Tokyo Night styleset | `--personal`. `aerc`; accounts in `.config/aerc/accounts.conf` (local only), app passwords in the Keychain (`aerc-gmail`) |
| broot | Tree navigator | `br` |
| jq, yq | JSON / YAML processing | `jq .key`, `yq .key file.yaml` |
| jless | Interactive JSON viewer | `jless file.json`, `curl … \| jless` |
| glow | Render Markdown | `glow README.md` |
| rm-improved (`rip`) | Safe delete to a graveyard | `rip file`, `rip -u` to undo |
| sevenzip | Archives | `7zz x file.7z` |
| parallel | Run commands in parallel | `parallel cmd ::: a b c` |
| tldr | Short man pages | `tldr tar` |
| grc | Colourise command output | `grc ping host` |

### System & disk
| Tool | Purpose | Usage |
|---|---|---|
| btop | Resource monitor | `btop` |
| macmon | Apple Silicon CPU/GPU/power, no sudo | `macmon` |
| procs | Modern `ps` | `procs node` |
| dust, duf | Disk usage by folder / by volume | `dust`, `duf` |
| dua-cli | Find and delete large files | `dua i` |
| gping | Ping with a graph | `gping host` |
| neofetch, nerdfetch | System info banners | `nerdfetch` |
| switchaudio-osx | Switch audio output | `SwitchAudioSource -s "AirPods"` |
| nowplaying-cli | Control media playback | `nowplaying-cli togglePlayPause` |
| mas | Mac App Store CLI | `mas outdated`, `mas upgrade` |

### Git & GitHub
| Tool | Purpose | Usage |
|---|---|---|
| gh, gh-dash | GitHub CLI; PR/issue dashboard | `gh pr create`, `gh dash` |
| lazygit | Git TUI | `lazygit` |
| gitleaks | Secret scanner; this repo's pre-commit hook | Runs on `git commit`; `gitleaks git -v .` scans history |
| git-delta | Diff pager (set as git's pager) | Automatic |
| git-lfs | Large file storage | `git lfs track "*.psd"` |
| gitbatch | Update many repos at once | `gitbatch` in a parent dir |
| changie | Changelog fragments | `changie new`, `changie batch` |

### Languages & runtimes
| Tool | Purpose | Usage |
|---|---|---|
| mise | Version manager for everything | `mise use node@24`, `mise ls`, `mise run <task>`; aliases `m`, `mu`, `mr` |
| node 24 (mise) | JavaScript runtime | Pin per project with `mise use` |
| python (mise), python@3.10–3.12 (brew) | Python; brew versions back other formulae | `mise use python@3.12` |
| uv | Python packages, venvs, tools | `uv run`, `uv tool install X`, `uv tool upgrade --all` |
| go (mise) + Go tools | air, dlv, gci, golangci-lint, gomarkdoc, gum, swag, envexample | `air` live reload, `golangci-lint run` |
| delve | Go debugger | `dlv debug` |
| rust | Rust toolchain | `cargo build` |
| lua | Lua (SketchyBar config) | — |
| openjdk@21, gradle | Java + builds (Java 17 via mise per project) | `gradle build` |
| black, ruff, poetry (uv) | Python formatter, linter, packaging | `ruff check .`, `black .`, `poetry install` |

### APIs, HTTP & networking
| Tool | Purpose | Usage |
|---|---|---|
| posting | Postman-style API client in the terminal | `posting` |
| hurl | HTTP requests and tests in plain text | `hurl --test api.hurl` |
| httpie (uv) | Friendly `curl` | `http GET api.example.com` |
| mitmproxy | Intercept/inspect traffic in the terminal | `mitmproxy`, `mitmweb`; trust its cert only while debugging |
| openapi-generator | Clients/servers from OpenAPI specs | `openapi-generator generate -i spec.yaml -g go` |
| unbound | Local DNS resolver | — |
| Tailscale | Private network between devices | Menu bar |

### Containers, cloud & data
| Tool | Purpose | Usage |
|---|---|---|
| docker, docker-compose, docker-credential-helper | Container CLI | `docker compose up` |
| colima | Container runtime (Docker Desktop is not used) | `colima start`; `docker context ls` shows colima |
| lazydocker | Docker TUI | `lazydocker` |
| kubernetes-cli, k9s | Kubernetes CLI and TUI | `kubectl get pods`, `k9s` |
| awscli | AWS CLI | `aws s3 ls` |
| postgresql@18, libpq | Postgres server and client libs | `brew services start postgresql@18`, `psql` |
| harlequin (uv) | SQL IDE in the terminal (Postgres, MySQL, SQLite, DuckDB) | `harlequin -a postgres "postgresql://…"` |

### Media, images & documents
| Tool | Purpose | Usage |
|---|---|---|
| ffmpeg | Convert audio and video | `ffmpeg -i in.mov out.mp4` |
| imagemagick, pngquant, pngpaste | Edit/compress images; paste clipboard to PNG | `magick in.png -resize 50% out.png`, `pngpaste out.png` |
| tesseract | OCR | `tesseract scan.png out` |
| poppler | PDF tools | `pdftotext file.pdf` |
| d2 | Diagrams from text | `d2 diagram.d2 out.svg` |

### Work & productivity CLIs
| Tool | Purpose | Usage |
|---|---|---|
| bitwarden (mise) | Bitwarden password manager CLI | `bw get item name` |
| bitwarden-secrets-manager (mise) | Bitwarden Secrets Manager CLI (`bws`); token in the Keychain, see `bws()` in `06-tools.zsh` | `bws secret list` |
| just | Project command runner | `just <recipe>` (justfile) |
| numi-cli | Natural-language calculator (Alfred `n`) | `numi-cli "20% off $80"` |
| Claude Code, ant | AI coding assistant and Claude Platform CLI (Claude Code: Homebrew cask on macOS, Anthropic's apt repo on Kali; both on the stable channel) | `claude`, `ant` |

### Keyboard & window management
| App | Purpose | Notes |
|---|---|---|
| AeroSpace | Tiling window manager | Starts at login via its config |
| SketchyBar + borders | Status bar; focused-window border | `brew services`; reload with ⌃⌥⇧R or `sketchybar --reload` |
| Karabiner-Elements | Hyper key, app hotkeys | Install from karabiner-elements.pqrs.org |
| Alfred 6 (+ Powerpack) | Launcher, clipboard history, workflows | ⌥Space; workflows: Numi, Logos |
| Homerow | Click anything by typing labels | Set its shortcut in Homerow settings |
| Leader Key | Launch apps, folders, screenshots and reloads by key sequence | Hyper+Space, then e.g. `a s` Slack, `o p` ~/projects, `s a` capture area, `r r` reload AeroSpace and SketchyBar; `?` shows the cheatsheet |
| SketchyVim (`svim`) | Vim keys in every macOS text field | Esc → normal mode (SketchyBar shows `[N]`); skipped in Ghostty, Terminal, Alfred, Leader Key and Homerow |
| Vimium (Firefox add-on) | Keyboard browsing | `f` follows a link, `?` for help |
| SF Symbols | Apple icon browser (SketchyBar icons) | — |

### Fonts
FiraCode Nerd Font, FiraMono Nerd Font, Monaspace, Noto Color Emoji, Symbols Nerd Font, and sketchybar-app-font (downloaded by setup.sh).

## Setapp apps

Personal (Setapp subscription): install these from Setapp; they aren't in any Brewfile. `setup.sh --personal` applies their shortcuts, settings and login items once they exist.

| App | Purpose | Setup notes |
|---|---|---|
| CleanShot X | Screenshots, recording, OCR, scrolling capture | Shortcuts match the native ones (see above); starts at login |
| Bartender | Hides and arranges menu bar icons | Most icons hidden; new items go to the hidden section |
| iStat Menus | System stats and alerts | Weather icon only (SketchyBar shows the rest); alerts: temperature > 95 °F, memory pressure > 80 %, < 20 GB free on Macintosh HD, low battery |
| Lungo | Keep the Mac awake | The **only** keep-awake tool; starts at login, on for 8 h |
| Numi | Notepad calculator | Alfred uses `numi-cli` instead of the app |
| Permute | Media converter | Presets: "Slack / Teams (small MP4)", "GIF (10 fps, small)" |
| PixelSnap | Measure on screen | Starts at login |
| Proxyman | HTTP debugging proxy | Doesn't take over the system proxy at launch |
| Nitro PDF Pro | PDF editing, forms, OCR | Make it the default PDF app (manual) |

## Other apps (installed manually)

Claude, Figma, Firefox, Google Chrome, Microsoft Edge, Slack, Microsoft Teams, Zoom, Postman, Scrivener, Moonlight, Razer Synapse, Steam, CurseForge and Minecraft. Firefox, Postman and Leader Key come from the Brewfile; the rest are installed from their own sites or the App Store.

## Mail

Only with `--personal` (`Brewfile.personal`).

- **Mailspring** is the mail app: both Gmail accounts plus Proton, in one inbox, on AeroSpace workspace 3.
- **Proton Mail Bridge** is required for Proton in any desktop client (paid Proton plan). Sign in to Bridge once; it then serves each Proton account on `127.0.0.1` (IMAP 1143, SMTP 1025, STARTTLS) with its own generated password. Let it install its certificate in the Keychain when it asks.
- **aerc** (terminal) reads the same accounts. Gmail uses app passwords, Proton uses Bridge's passwords, all in the Keychain; see `.config/aerc/accounts.conf` (local only).

## Kali Linux

The same repo sets up Kali (rolling): `./setup-kali.sh` (`--dry-run` to preview, `--yes` for no prompts, `--no-languages` to skip Node/Python/Go). Run it as your normal user; it uses sudo only for apt.

- **Packages:** tools Kali packages come from **apt** (Kali's repos only: no Debian/Ubuntu repos or PPAs), so `sudo apt update && sudo apt full-upgrade` keeps them patched. Tools Kali doesn't package (starship, atuin, zellij, yazi, gh, uv, hyperfine, yq…) come from **mise**, per user. In `.config/mise/config.toml`, `os = ["macos"]` marks the tools apt provides on Kali.
- **Claude Code:** from Anthropic's signed apt repo, `stable` channel, the same channel as the Homebrew cask on macOS. `setup-kali.sh` checks the signing key's fingerprint before trusting it, and limits the key to that one repo. It updates with `apt full-upgrade`. Run `claude` once to sign in.
- **Shell:** the same zsh config; `00-platform.zsh` sets the plugin paths per OS and keeps Kali's command-not-found and coloured `ip`/`diff`. Debian names are shimmed in `~/.local/bin` (`bat` → `batcat`, `fd` → `fdfind`), and `pbcopy`/`pbpaste` use wl-clipboard or xclip, so Zellij's copy works unchanged.
- **Linked:** everything except the macOS apps (AeroSpace, SketchyBar, borders, Karabiner, Leader Key, SketchyVim) and personal mail/calendar (aerc, khal, vdirsyncer), which stay off the Kali box. Bitwarden tools are macOS-only too (`stow_ignore` in the justfile, `os` in the mise config).
- **Kept from Kali:** `~/.profile`, `~/.zprofile`, `~/.bashrc`, the desktop and QTerminal. Kali's default `~/.zshrc` is moved to `~/.dotfiles-backup/<date>/`. Don't use kali-tweaks' shell/prompt settings: they edit `~/.zshrc`, which is now this repo's file.
- **Terminal:** set QTerminal's font to Fira Code (apt); icons come from the Nerd Font symbols that `setup-kali.sh` installs (checksum-verified). Kali doesn't package Ghostty: `--ghostty` builds it from Ghostty's signed release tarball (minisign-verified) into `~/.local`, using Kali's GTK libraries and the Zig version the release names (from mise). The same `~/.config/ghostty` config is used; the `macos-*` lines and the global quick-terminal hotkey don't apply on Linux. To update, change `ghostty_version` in `setup-kali.sh` to match the Mac and run it again with `--ghostty`.
- **Zellij** starts automatically in local terminals, not over SSH.

### Kali desktop (`./setup-kali.sh --desktop`)

Kali's own i3 desktop (`kali-desktop-i3`), configured as the Linux counterpart of AeroSpace + SketchyBar. Xfce stays available as a session at the login screen. Super is the modifier, so Alt stays free for Zellij.

| Mac | Kali | Config |
|---|---|---|
| AeroSpace | i3 + autotiling: the same first four workspaces (`1:dev` … `4:docs`), then pentest stages `5:recon`, `6:scan`, `7:exploit`, `8:post`, `9:report`, app rules, gaps, focus/move/resize keys on Super | `.config/i3/config` (key map at the top) |
| SketchyBar | Polybar: Kali logo, workspaces with icons, i3 mode hints, window title, mic, volume, network, CPU, memory, battery, clock, tray | `.config/polybar/` |
| JankyBorders | i3 border colors + picom rounded corners and shadows | `.config/picom/picom.conf` |
| Leader Key | i3 leader mode: Super+Space (or Hyper+Space), then `t` terminal, `f` Firefox, `a` apps, `o` folders, `s` screenshots, `r` reload | `.config/i3/config` |
| Alfred | rofi: Super+D apps, Super+Tab windows | `.config/rofi/` |
| Ghostty + quick terminal | Ghostty if built with `--ghostty`, otherwise kitty (Tokyo Night, Fira Code); drop-down kitty on Super+` / Hyper+` | `.config/kitty/kitty.conf`, `.config/i3/scripts/terminal.sh` |
| Notifications | dunst | `.config/dunst/dunstrc` |
| Karabiner | keyd (`--keyd`): Caps Lock taps Escape, holds Hyper | `etc/keyd/default.conf` → `/etc/keyd/` |

These configs are linked only on Linux. `.xsessionrc` sets `_JAVA_AWT_WM_NONREPARENTING=1` in i3 sessions, so Burp Suite and other Java apps don't draw blank windows. Put any image at `~/.config/wallpaper` to replace Kali's wallpaper and lock screen.

## Personal

Optional: `./setup.sh --personal`. Without the flag none of it is installed or configured. Tools are listed in [`Brewfile.personal`](Brewfile.personal):

| What | Purpose | Notes |
|---|---|---|
| Bible Study (App Store) | Bible reading and study | Needs an App Store sign-in |
| Logos | Bible study library | Install from logos.com (no cask); Hyper+L and the Alfred Logos workflow open it |
| `python@3.14` | Base of the `theology-sources` Claude skill's venv (`~/.claude/skills/theology-sources`) | mise has its own Python |
| QMK, QMK Toolbox, arm-gcc, avr-gcc | Build and flash keyboard firmware | `qmk setup` once (clones `~/qmk_firmware`), then `qmk compile`, `qmk flash` |
| Mailspring, Proton Mail Bridge, aerc, w3m | Gmail + Proton mail | See [Mail](#mail) |
| android-commandlinetools | Android SDK tools | `sdkmanager`, `adb`; Java and Gradle stay in the main Brewfile |
| Setapp app settings | CleanShot X shortcuts (and turning off the native screenshot shortcuts it replaces), Proxyman, login items for CleanShot X, Lungo, Bartender, PixelSnap | See [Setapp apps](#setapp-apps) |

## Pentesting

Optional: `./setup.sh --pentest` on the Mac, `./setup-kali.sh --pentest --remote` on the Kali box. Without the flag none of it is installed; the shell commands below exist either way but do nothing until used.

**Where to work.** The Kali box is the main tool; from the Mac, reach it over Tailscale (`ssh kali`, or `kz` for its Zellij session). Run exploits and untrusted tools in the Kali container or the UTM VM, not on macOS, which holds personal mail and Bitwarden.

| On the Mac | What it is |
|---|---|
| `kz`, `ssh kali` | The Kali box over Tailscale. Its sshd takes keys only, only from tailnet addresses; keys come from `github.com/nanomoffet.keys` |
| `ssh kali-socks` | SOCKS proxy on 127.0.0.1:1080 through the Kali box: set it as Burp's upstream SOCKS proxy to test from Kali's network |
| `just kali` | Kali's command-line tools (`kali-linux-headless`) in a container, with the vault at `/root/engagements`. Has `NET_RAW`/`NET_ADMIN` and `/dev/net/tun`, so HTB or client VPNs (`openvpn`) run inside it, not on the Mac. Rebuild: `just kali-build` |
| `just kali-vm` | Downloads Kali's ARM installer (checks the signature with Kali's key and the checksum) and creates a UTM VM on bridged networking (its own LAN address, for LLMNR/ARP-style tests). Then tick "Enable Rosetta" in its settings, install Kali, and run `setup-kali.sh --desktop` inside |
| `Brewfile.pentest` | nmap, ffuf, feroxbuster, gobuster, nuclei, httpx, subfinder, katana, sqlmap, hashcat (uses the M1 Max GPU), john, jadx, apktool, Ghidra, socat; Burp Suite Community, Caido, Wireshark, UTM |
| uv tools | impacket, NetExec (`nxc`, pinned release), BloodHound CE ingestor, frida-tools, objection |
| `just pentestgpt` | Clones your PentestGPT fork to `~/projects/PentestGPT` (or updates it) and puts `pentestgpt-legacy` and `pentestgpt-agent` on PATH. Both default to gpt-oss:20b on the Ollama PC over Tailscale (`.env`, `providers.toml`: created if missing, never committed) |

**Engagements** (`.config/zsh/config.d/08-pentest.zsh`, same commands on Kali):

- `engage <name>` opens `~/engagements/<name>` (`scope/ recon/ loot/ notes/ screenshots/ logs/`, notes template) in its own Zellij session `eng-<name>`. Its shells keep their own history in `logs/zsh_history`; atuin doesn't record anything under `~/engagements` (`cwd_filter`), so Ctrl-R searches the engagement's history instead. The prompt shows the engagement in red.
- On the Mac, `~/engagements` is an encrypted vault (AES-256 sparse bundle, `just vault-create` once). `vault-open` takes the password from a Bitwarden Secrets Manager secret named `engagements-vault` (through `bws`) when there is one, and asks otherwise; it is never stored in the Keychain itself. It's excluded from Time Machine and Spotlight. `engage` opens it; `vault-close` locks it (it stops the Kali container first). On Kali, `~/engagements` sits on the LUKS-encrypted disk.
- `rec` records the pane (asciinema) into `logs/`; `serve [port]` serves the folder over HTTP; `listen [port]` is a netcat listener with line editing; `myip`, `tunip` show the public and VPN addresses.
- `$WORDLISTS`: `/usr/share/wordlists` on Kali (`seclists/`, `rockyou.txt.gz`), `~/.local/share/wordlists` on the Mac (`just wordlists`: SecLists, pinned, and `rockyou.txt`), so commands work on both.

**Browser.** `pbrowser` opens a separate Firefox profile ("pentest", `just pentest-browser`) that sends everything to Burp on 127.0.0.1:8080, makes no background requests of its own, and saves no passwords or form data. `just burp-ca` (Burp running) trusts Burp's certificate in that profile only. Caido: set its listener to 127.0.0.1:8081 and switch the profile's proxy port.

**Keys.** Leader Key `p`: `b` Burp, `c` Caido, `f` pentest Firefox, `w` Wireshark, `u` UTM, `g` Ghidra, `e` engagements, `k` Kali box. AeroSpace workspace 8 (Alt+8) holds Burp, Caido, Wireshark, UTM and Ghidra.

**macOS limits.** SYN scans (`nmap -sS`) need sudo; the firewall asks before a listener accepts connections; `nc`, `sed` and friends are BSD versions; ARP, LLMNR and Wi-Fi attacks need the Kali box or the bridged VM.

## Conventions

- **Secrets never go in this repo.** Tokens come from keychains (`gh auth token`) or are entered at setup time.
- **One tool per job:** mise for versions, uv for Python CLIs, Lungo for keep-awake, CleanShot for screenshots, Alfred for launching.
- **Editing configs:** see below.

## Editing configs (Stow)

`~/.config/<app>`, `~/.zshrc`, `~/.zshenv` and `~/.scripts` are symlinks into this repo, made by GNU Stow. **Edit them in place**: the change is already in the repo, so review `git diff` and commit.

Each app folder is linked as a **whole folder** (`~/.config/nvim → ~/dotfiles/.config/nvim`), never file by file. That is what keeps Neovim working:

- **Adding a plugin:** create `lua/plugins/<name>.lua` from Neovim as usual; the file is created in the repo.
- **Updating plugins:** `:Lazy update` rewrites `lazy-lock.json` in the repo. Commit it with a message like "nvim: update plugins". `:Lazy restore` (or `just nvim-restore`) goes back to the committed versions on any machine. LazyVim extras (`:LazyExtras`) are saved in `lazyvim.json` the same way.
- Plugin code itself lives in `~/.local/share/nvim` and is never in the repo.

The old Stow setup broke because the app folder already existed when it was linked, so Stow linked each file separately: new plugin files then landed only in `~/.config/nvim`, and links pointed at `~/.dotfiles`, which no longer exists. `setup.sh` now moves existing folders aside before linking, and `just check` reports any missing or broken links.

Common tasks:

| Task | Command |
|---|---|
| Track a new app's config | `just adopt <app>` (moves `~/.config/<app>` here and links it back), then `git add` |
| A config disappeared, or a pull added one | `just link` |
| Check links, broken links and secrets | `just check` |
| Stop tracking an app | `rm ~/.config/<app>` (the link), `git mv .config/<app>` out of the repo, copy it back to `~/.config` |

Apps that rewrite their own config (btop, Karabiner, Leader Key) will show up in `git diff` after you change a setting in their UI; commit or `git restore` as you like.

**Secrets:** `.githooks/pre-commit` runs gitleaks on every commit and refuses the commit if it finds a token or key. If it's a false positive, add the fingerprint it prints to `.gitleaksignore`.
