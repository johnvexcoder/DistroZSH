# =============================================================================
# DistroZSH - 24-aliases.zsh (aliases + color support)
# =============================================================================
#
# Color support for ls, less and man, plus handy aliases. The list-colors
# completion style is derived from LS_COLORS so completion and ls always agree.
#
# =============================================================================

# ---------------------------------------------------------------------------
# dircolors (GNU coreutils), cached
# ---------------------------------------------------------------------------
# `dircolors -b` was the only external program DistroZSH ran on every start.
# Its output only depends on the colors database (~/.dircolors or the one
# built into dircolors), on $TERM and on whether $COLORTERM is set, so it is
# cached per terminal type in ~/.cache/distrozsh/ and regenerated only when
# ~/.dircolors or the dircolors binary is newer than the cache.
# ---------------------------------------------------------------------------
_distrozsh_load_dircolors() {
    local db=""
    [[ -r "$HOME/.dircolors" ]] && db="$HOME/.dircolors"
    local dir="${XDG_CACHE_HOME:-$HOME/.cache}/distrozsh"
    local cache="$dir/dircolors-${${TERM:-dumb}//\//_}${COLORTERM:+-colorterm}.zsh"
    if [[ ! -s "$cache" || "$cache" -ot /usr/bin/dircolors \
          || ( -n "$db" && "$cache" -ot "$db" ) ]]; then
        local out
        out="$(dircolors -b ${db:+"$db"})" || return 1
        if [[ -d "$dir" ]] || mkdir -p "$dir" 2>/dev/null; then
            # Write to a temporary file and rename it into place, so a shell
            # starting at the same moment never reads a half-written cache.
            if print -r -- "$out" >| "$cache.$$" 2>/dev/null \
                && zmodload -F zsh/files b:zf_mv 2>/dev/null \
                && zf_mv -f -- "$cache.$$" "$cache" 2>/dev/null; then
                source "$cache"
                return
            fi
        fi
        eval "$out" # cache not writable: use the fresh output directly
        return
    fi
    source "$cache"
}

if [[ -x /usr/bin/dircolors ]]; then
    _distrozsh_load_dircolors
    export LS_COLORS="$LS_COLORS:ow=30;44:" # fix ls color for folders with 777 permissions

    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
    alias diff='diff --color=auto'
    alias ip='ip --color=auto'

    export LESS_TERMCAP_mb=$'\E[1;31m'     # begin blink
    export LESS_TERMCAP_md=$'\E[1;36m'     # begin bold
    export LESS_TERMCAP_me=$'\E[0m'        # reset bold/blink
    export LESS_TERMCAP_so=$'\E[01;33m'    # begin reverse video
    export LESS_TERMCAP_se=$'\E[0m'        # reset reverse video
    export LESS_TERMCAP_us=$'\E[1;32m'     # begin underline
    export LESS_TERMCAP_ue=$'\E[0m'        # reset underline
    export MANROFFOPT="-c"

    # Take advantage of $LS_COLORS for completion as well
    zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
    zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
fi

unfunction _distrozsh_load_dircolors

# some more ls aliases
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'
