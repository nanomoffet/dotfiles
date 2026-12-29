# ─── Completions ─────────────────────────────────────────────────────────────

# Colored completion lists (Oh My Zsh's defaults, set here since only its
# library is loaded now)
zstyle ':completion:*' list-colors 'di=1;36' 'ln=35' 'so=32' 'pi=33' 'ex=31' 'bd=34;46' 'cd=34;43' 'su=30;41' 'sg=30;46' 'tw=30;42' 'ow=30;43'

# Docker CLI completions
fpath=($HOME/.docker/completions $fpath)

# Init completions (must be after fpath modifications)
# Full check (compaudit + dump rebuild) at most once a day; otherwise reuse
# the dump. After installing a tool whose completions don't show: rm ~/.zcompdump
autoload -Uz compinit
() {
    setopt local_options extended_glob   # for the (…mh-24) qualifier
    local -a fresh=(~/.zcompdump(N.mh-24))
    if (( $#fresh )); then
        compinit -C   # dump is under 24 h old: trust it
    else
        compinit      # full check, rewrites the dump
    fi
}

# fzf-tab (fuzzy Tab completion; must load after compinit)
[[ -f /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh ]] && source /opt/homebrew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh

# fzf-tab previews: folder contents for cd/zoxide/eza, file contents for
# editors and pagers, the full command for kill. `<` and `>` switch groups.
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no          # fzf-tab replaces the select menu
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' fzf-flags --height=50% --layout=reverse --border
zstyle ':fzf-tab:complete:(cd|z|__zoxide_z|eza|ls|lt):*' fzf-preview \
    'eza -1 --color=always --icons $realpath'
zstyle ':fzf-tab:complete:(nvim|vim|bat|cat|less):*' fzf-preview \
    '[[ -d $realpath ]] && eza -1 --color=always --icons $realpath || bat --color=always --style=numbers --line-range=:200 $realpath'
zstyle ':completion:*:*:*:*:processes' command 'ps -u $USER -o pid,user,comm -w -w'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview \
    '[[ $group == "[process ID]" ]] && ps -p $word -o command= -w -w'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-flags --preview-window=down:3:wrap
zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview \
    'git diff $word | delta --paging=never'
