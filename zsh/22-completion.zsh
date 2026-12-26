# =============================================================================
# DistroZSH - 22-completion.zsh (completion)
# =============================================================================
#
# Native ZSH completion with:
#   * case-insensitive matching
#   * colored completion
#   * menu selection with TAB
#   * completion caching (dump written to ~/.cache/zcompdump, compiled to .zwc)
#   * a full security audit (compaudit) at most once a day, not on every start
#   * verbose descriptions and group names
#
# This block mirrors the stock Kali/Debian configuration (byte-for-byte
# compatible behaviour) so the experience feels native on Debian-family
# distributions.
#
# =============================================================================

# Load the completion system. The dump file is written to ~/.cache/zcompdump.
#
# A full `compinit` audits the permissions of every directory in $fpath and
# re-scans every completion function; that is roughly half of DistroZSH's
# startup time. It only needs to happen when something may have changed, so:
#
#   * dump missing or older than 24h  -> full compinit (audit + rebuild)
#   * otherwise                       -> compinit -C  (trust the dump)
#
# The dump is then compiled to zcompdump.zwc, which `source` picks up
# automatically. zcompile is a builtin: no extra process is started.
# Newly installed completions appear after at most a day, or right away with:
#   rm ~/.cache/zcompdump && exec zsh
autoload -Uz compinit
() {
    setopt local_options extended_glob
    local dump="${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump"
    [[ -d "${dump:h}" ]] || mkdir -p "${dump:h}"
    if [[ ! -s "$dump" || -n "$dump"(#qN.mh+24) ]]; then
        compinit -d "$dump"
        touch "$dump" 2>/dev/null # compinit keeps an unchanged dump's mtime
    else
        compinit -C -d "$dump"
    fi
    if [[ -s "$dump" && ( ! -s "$dump.zwc" || "$dump" -nt "$dump.zwc" ) ]]; then
        zcompile -R -- "$dump.zwc" "$dump" 2>/dev/null
    fi
}

zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' rehash true
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'
