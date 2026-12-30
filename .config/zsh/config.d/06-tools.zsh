# ─── Tool Initialisation ─────────────────────────────────────────────────────

# Mise (polyglot runtime manager) — first, because most tools below
# (zoxide, starship, fzf, gh, nvim, …) are installed by mise
# (Not cached: its output embeds the current PATH.)
eval "$(mise activate zsh)"

# Cached init scripts: `tool init zsh` output is saved in ~/.cache/zsh-init
# and regenerated when the tool's binary changes (an upgrade or a move).
# Saves ~55 ms a shell. After changing a tool's init flags: rm -r ~/.cache/zsh-init
_cached_init() {
    local name=$1; shift
    local bin=${commands[$1]:A} cache=~/.cache/zsh-init/$name.zsh first
    [[ -n $bin ]] || return
    [[ -s $cache ]] && read -r first <$cache
    if [[ $first != "# $bin" || $bin -nt $cache ]]; then
        mkdir -p ${cache:h}
        { print -r -- "# $bin"; "$@" } >|$cache
    fi
    source $cache
}

# Zoxide (smart cd)
_cached_init zoxide zoxide init zsh

# Starship prompt
# Workaround (2026-12-29): Kali's zsh 5.9.2-2+b1 was built against glibc 2.44
# while libc6 is still 2.43, so zsh/mathfunc can't load and starship's int()
# fails on every prompt. While that's so, skip starship's mathfunc load and
# time with an integer variable instead. Inert once mathfunc loads; delete then.
if zmodload zsh/mathfunc 2>/dev/null; then
    _cached_init starship starship init zsh
else
    zmodload() { [[ $* == zsh/mathfunc ]] || builtin zmodload "$@" }
    _cached_init starship starship init zsh
    unfunction zmodload
    __starship_get_time() {
        local -i ms
        (( ms = EPOCHREALTIME * 1000 ))
        STARSHIP_CAPTURED_TIME=$ms
    }
fi

# fzf key bindings: Ctrl-T files, Alt-C directories (Ctrl-R is atuin's, below)
# fd instead of find: faster, skips .git and whatever .gitignore lists, but
# shows other hidden files. Previews: bat for files, an eza tree for folders.
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height=50% --layout=reverse --border --info=inline'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}' --bind 'ctrl-/:toggle-preview'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons {}' --bind 'ctrl-/:toggle-preview'"
# `**<Tab>` completion (e.g. vim **<Tab>) uses fd too
_fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1"; }
_fzf_compgen_dir()  { fd --type d --hidden --follow --exclude .git . "$1"; }
_cached_init fzf fzf --zsh

# Atuin (searchable shell history; Ctrl-R, up arrow left alone)
_cached_init atuin atuin init zsh --disable-up-arrow

# Zellij (terminal multiplexer) – reuse the newest session that no window is
# attached to (e.g. one left by closing a window), else start a new one.
# Every terminal used to start a new session, and they piled up. (Zellij's
# own ZELLIJ_AUTO_ATTACH can't choose when several sessions are running.)
# Not over SSH: a remote login gets a plain shell (start zellij by hand).
if [[ -z "$ZELLIJ" && -z "$INTELLIJ_ENVIRONMENT_READER" && -z "$ZELLIJ_NO_AUTOSTART" && -z "$SSH_CONNECTION" ]] && (( $+commands[zellij] )); then
    _zellij_autostart() {
        local s clients target
        local -a lines
        # Listed oldest first, so the last match is the newest.
        for s in ${(f)"$(zellij list-sessions -n -s 2>/dev/null)"}; do
            # Exited sessions answer with an error instead of the header.
            clients=$(zellij -s "$s" action list-clients 2>/dev/null)
            [[ $clients == CLIENT_ID* ]] || continue
            # Only the header line: no window is attached.
            lines=(${(f)clients})
            (( $#lines == 1 )) && target=$s
        done
        if [[ -n $target ]]; then
            zellij attach "$target"
        else
            zellij
        fi
    }
    _zellij_autostart
fi

if [[ -n "$ZELLIJ" ]]; then
    autoload -Uz add-zsh-hook

    # Tab renaming – name the tab after the current folder.
    # Only the tab's first tiled pane renames it, so panes in different
    # folders don't fight over the name. A name set by hand (or by a layout)
    # is left alone: the tab is renamed only while it still has its default
    # "Tab #N" name or the name this hook last gave it.
    _zellij_tab_rename() {
        (( $+commands[jq] )) || return
        local name=${PWD:t}
        [[ $PWD == $HOME ]] && name="~"

        local row tab_id owner cur last
        row=$(zellij action list-panes -t -j 2>/dev/null | jq -r --argjson me "${ZELLIJ_PANE_ID:--1}" '
            map(select(.is_plugin | not)) as $t
            | ($t[] | select(.id == $me)) as $self
            | ([$t[] | select(.tab_id == $self.tab_id and (.is_floating | not)) | .id] | min) as $owner
            | "\($self.tab_id)\t\($owner == $me)\t\($self.tab_name)"' 2>/dev/null) || return
        IFS=$'\t' read -r tab_id owner cur <<<"$row"
        [[ -n $tab_id && $owner == true ]] || return

        local dir="${TMPDIR:-/tmp}/zellij-tabnames-$UID/$ZELLIJ_SESSION_NAME"
        [[ -r $dir/$tab_id ]] && last=$(<$dir/$tab_id)
        [[ $cur == "Tab #"<-> || ( -n $last && $cur == $last ) ]] || return
        [[ $cur == $name ]] && return

        zellij action rename-tab-by-id "$tab_id" "$name" &&
            mkdir -p "$dir" && print -r -- "$name" >"$dir/$tab_id"
    }
    _zellij_tab_rename_bg() { _zellij_tab_rename &! }
    add-zsh-hook chpwd _zellij_tab_rename_bg
    _zellij_tab_rename_bg   # set name on shell start
fi

# Yazi – shell wrapper that changes CWD on exit
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

# bws (Bitwarden Secrets Manager): macOS only, its token is in the Keychain.
if [[ $DOT_OS == macos ]]; then
    # Completions first: generating them runs the real bws, before the wrapper
    # below takes the name.
    _cached_init bws-completions bws completions zsh

    # Bitwarden Secrets Manager CLI. The access token lives in the macOS Keychain
    # (never in a file or exported into every shell) and is handed to bws only
    # for the command being run. Store or replace it, in a normal shell:
    #   security add-generic-password -U -a "$USER" -s bws-access-token -w
    # (it asks for the token, so it never lands in shell history)
    bws() {
        local token=${BWS_ACCESS_TOKEN:-$(security find-generic-password -a "$USER" -s bws-access-token -w 2>/dev/null)}
        if [[ -n $token ]]; then
            BWS_ACCESS_TOKEN=$token command bws "$@"
            return
        fi
        # No token: --help, --version and the like still work; anything else
        # fails in bws, so say where the token goes.
        command bws "$@" && return
        local rc=$?
        print -u2 'bws: no access token in the Keychain. Add it with:'
        print -u2 '  security add-generic-password -U -a "$USER" -s bws-access-token -w'
        return $rc
    }
fi
