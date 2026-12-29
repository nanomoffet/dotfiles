# dotfiles

My macOS setup: a keyboard-first workflow built around AeroSpace (tiling windows), SketchyBar (status bar), Ghostty + zellij (terminal), Neovim (LazyVim) and Alfred.

## Quick start

```sh
git clone git@github.com:nanomoffet/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh --dry-run   # show every step without changing anything
./setup.sh             # interactive; add --yes to accept every default
```

`setup.sh` can be run again safely. It skips anything already in place, and before replacing a config that differs it saves the old one as `<name>.backup`. It ends with a summary of what succeeded, what it skipped, and what you still need to do by hand.

What it does, in order:

1. **macOS settings:** keyboard repeat, trackpad, Dock, Finder, menu bar auto-hide, sleep timers, and turning off built-in shortcuts that other apps take over (⌘Space, Notification Center, and the screenshot shortcuts ⇧⌘3/4/5).
2. **Security:** turns on the firewall and offers to turn on FileVault.
3. **Homebrew:** installs everything in [`Brewfile`](Brewfile).
4. **Shell:** Oh My Zsh, Homebrew zsh as the default shell, zplug plugins.
5. **Git and SSH:** an SSH key if missing, git identity, delta as the pager.
6. **Configs:** copies `.zshrc`, `.zshenv`, `.config/*`, `.scripts` and the wallpaper into place.
7. **Zellij plugins:** zsm, zellij-autolock, zjstatus, zellij-forgot and zellij-tab-config.
8. **Runtimes:** `mise install` for Node, Python, Go, Java and CLI tools; `uv tool install` for Python CLIs; `numi-cli`.
9. **GitHub:** `gh auth login`. `GITHUB_TOKEN` is never written to disk; `.zshenv` reads it from gh's keychain login in each new shell.
10. **Login items and app settings:**
    - Login items for the menu bar apps.
    - CleanShot X shortcuts.
    - Proxyman's proxy setting.
    - Alfred hotkeys and the Numi workflow.
11. **Services:** SketchyBar, borders and AeroSpace.

**Manual steps afterwards:**
- Grant Accessibility permission to AeroSpace, SketchyBar, borders, Karabiner-Elements, Homerow, Alfred and CleanShot X.
- Install the [Setapp](#setapp-apps) apps from Setapp.
- Sign in to the App Store (needed for `mas`), Tailscale and Alfred's Powerpack.
- If Alfred hadn't been opened yet when `setup.sh` ran, open it once and run `setup.sh` again to apply its hotkeys.
- Set Nitro PDF Pro as the default PDF app: Finder → Get Info on any PDF → Open With → Change All. macOS doesn't allow scripts to change this.

## Repo layout

| Path | What it is |
|---|---|
| `Brewfile` | Homebrew formulas, casks, Mac App Store apps and Go tools |
| `setup.sh` | Bootstrap script (see above) |
| `.zshrc`, `.config/zsh/config.d/*.zsh` | Shell config, split into numbered files: core, variables, plugins, aliases, completions, tools, keybindings |
| `.zshenv` | Exports `GITHUB_TOKEN` from `gh auth token` (holds no secret) |
| `.config/aerospace` | Tiling window manager bindings and workspaces |
| `.config/sketchybar` | Lua status bar config, plus C helpers for the CPU and network widgets |
| `.config/borders` | Coloured border around the focused window |
| `.config/karabiner` | Hyper key and app hotkeys |
| `.config/ghostty`, `.config/wezterm` | Terminal emulators |
| `.config/zellij` | Terminal multiplexer layouts and plugins |
| `.config/nvim` | LazyVim config and plugin lockfile |
| `.config/mise` | Global tool and runtime versions |
| `.config/starship.toml` | Prompt |
| `.config/yazi`, `.config/btop`, `.config/gh`, `.config/gh-dash` | File manager, system monitor, GitHub CLI and its dashboard |
| `alfred/workflows/numi` | Alfred workflow: `n <expression>` calculates with numi-cli |
| `.scripts` | Helper scripts: PR approve/close |

**Kept out of the repo (see `.gitignore`):** gh's `hosts.yml`, Atlassian (acli) and 1Password config, mail config, Karabiner's automatic backups, built SketchyBar binaries, and anything containing tokens or work account details.

## Keyboard shortcuts

**Hyper key (Karabiner):** Caps Lock held = ⌃⌥⇧⌘, tapped alone = Escape. Hyper+T Ghostty · Hyper+F Firefox · Hyper+L Logos.

**AeroSpace (windows)**

| Keys | Action |
|---|---|
| ⌥ H/J/K/L | Focus left/down/up/right |
| ⌥⇧ H/J/K/L | Move window |
| ⌥⌘ H/J/K/L | Join with the neighbouring window |
| ⌃⌥ H/J/K/L | Resize |
| ⌥ 1–7 | Switch workspace: 1 dev, 2 web, 3 mail, 4 docs, 5 slack, 6 teams, 7 call |
| ⌥⇧ 1–7 | Send window to workspace and follow it |
| ⌥ X | Previous workspace |
| ⌥ F / ⌥⇧ F | Fullscreen / macOS native fullscreen |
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
| WezTerm (nightly) | Second terminal, Lua-configurable | `.config/wezterm` |
| zellij | Multiplexer; auto-starts in every shell | `zellij`; plugins: zsm (sessions by zoxide dir), zjstatus, autolock, forgot (keybind cheatsheet) |
| zsh + Oh My Zsh + zplug | Shell and plugins | Plugins in `config.d/03-plugins.zsh` |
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
| colima / Docker Desktop | Container runtime (pick one) | `colima start` |
| lazydocker | Docker TUI | `lazydocker` |
| kubernetes-cli, k9s | Kubernetes CLI and TUI | `kubectl get pods`, `k9s` |
| awscli, localstack | AWS CLI; local AWS emulator | `aws s3 ls`, `localstack start` |
| heroku | Heroku CLI | `heroku logs --tail` |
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
| jira-cli, acli | Jira and Atlassian from the terminal | `jira issue list` |
| bitwarden (mise) | Bitwarden password manager CLI | `bw get item name` |
| just | Project command runner | `just <recipe>` (justfile) |
| numi-cli | Natural-language calculator (Alfred `n`) | `numi-cli "20% off $80"` |
| Claude Code, ant, auggie | AI coding assistants and Claude Platform CLI | `claude`, `ant`, `auggie` |
| android-commandlinetools | Android SDK tools | `sdkmanager`, `adb` |

### Keyboard & window management
| App | Purpose | Notes |
|---|---|---|
| AeroSpace | Tiling window manager | Starts at login via its config |
| SketchyBar + borders | Status bar; focused-window border | `brew services`; reload with ⌃⌥⇧R or `sketchybar --reload` |
| Karabiner-Elements | Hyper key, app hotkeys | Install from karabiner-elements.pqrs.org |
| Alfred 6 (+ Powerpack) | Launcher, clipboard history, workflows | ⌥Space; workflows: Numi, Logos |
| Homerow | Click anything by typing labels | Set its shortcut in Homerow settings |
| QMK, QMK Toolbox, arm-gcc, avr-gcc | Build and flash keyboard firmware | `qmk compile`, `qmk flash` |
| SF Symbols | Apple icon browser (SketchyBar icons) | — |

### Fonts
FiraCode Nerd Font, FiraMono Nerd Font, Monaspace, Noto Color Emoji, Symbols Nerd Font, and sketchybar-app-font (downloaded by setup.sh).

## Setapp apps

Install these from Setapp; they aren't in the Brewfile. `setup.sh` applies their shortcuts and settings once they exist.

| App | Purpose | Setup notes |
|---|---|---|
| CleanShot X | Screenshots, recording, OCR, scrolling capture | Shortcuts match the native ones (see above); starts at login |
| Bartender | Hides and arranges menu bar icons | Most icons hidden; new items go to the hidden section |
| iStat Menus | System stats and alerts | Weather icon only (SketchyBar shows the rest); temperature alert |
| Lungo | Keep the Mac awake | The **only** keep-awake tool; starts at login, on for 8 h |
| Numi | Notepad calculator | Alfred uses `numi-cli` instead of the app |
| Permute | Media converter | Presets: "Slack / Teams (small MP4)", "GIF (10 fps, small)" |
| PixelSnap | Measure on screen | Starts at login |
| Proxyman | HTTP debugging proxy | Doesn't take over the system proxy at launch |
| Nitro PDF Pro | PDF editing, forms, OCR | Make it the default PDF app (manual) |

## Other apps (installed manually)

Claude, Figma, Firefox, Google Chrome, Microsoft Edge, Slack, Microsoft Teams, Zoom, Postman, Docker Desktop, Scrivener, Logos and Bible Study, Moonlight, Razer Synapse, Steam, CurseForge and Minecraft. Firefox, Postman and Docker Desktop come from the Brewfile; the rest are installed from their own sites or the App Store.

## Conventions

- **Secrets never go in this repo.** Tokens come from keychains (`gh auth token`) or are entered at setup time.
- **One tool per job:** mise for versions, uv for Python CLIs, Lungo for keep-awake, CleanShot for screenshots, Alfred for launching.
- **Editing configs:** edit the live file in `~/.config`, copy it back into this repo, review `git diff`, and commit.
