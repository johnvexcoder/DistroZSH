# =============================================================================
# tests/helpers.zsh - tiny assertion library for the DistroZSH test suite
#
# Every test file is executed standalone with `zsh -f` (no rc files) and must
# end with `t_pass` so the runner can rely on the exit status.
# =============================================================================

_FAIL=0

t_ok()   { print -r -- "  ok: $1" }
t_fail() { print -r -- "  FAIL: $1" >&2; _FAIL=1 }
t_skip() { print -r -- "  SKIP: $1" }

t_eq() { # actual expected label
    if [[ "$1" == "$2" ]]; then
        t_ok "$3"
    else
        t_fail "$3 (got '$1', want '$2')"
    fi
}

t_contains() { # haystack needle label
    if [[ "$1" == *"$2"* ]]; then
        t_ok "$3"
    else
        t_fail "$3 (output does not contain '$2')"
    fi
}

t_true() { # condition-string label
    if eval "$1"; then
        t_ok "$2"
    else
        t_fail "$2 ($1)"
    fi
}

t_pass() {
    if [[ "$_FAIL" -eq 0 ]]; then
        return 0
    fi
    return 1
}
# -----------------------------------------------------------------------------
# Pseudo-terminal helpers (zsh/zpty) for tests that drive a real interactive
# shell. One session at a time, named "dz". Output read so far is in $T_OUT.
# -----------------------------------------------------------------------------
T_OUT=""

# Read until the output matches pattern, or timeout (s). Answers compinit's
# "insecure directories" question with y, as a user would on hosts whose
# fpath has group-writable directories (GitHub's Ubuntu runners do).
t_pty_expect() { # pattern [timeout]
    local chunk deadline=$(( SECONDS + ${2:-10} ))
    while (( SECONDS < deadline )); do
        while zpty -rt dz chunk 2>/dev/null; do T_OUT+="$chunk"; done
        if [[ "$T_OUT" == *"Ignore insecure directories and continue"* ]]; then
            T_OUT="${T_OUT//Ignore insecure directories and continue/(answered)}"
            zpty -w -n dz "y"
            continue
        fi
        [[ "$T_OUT" == $~1 ]] && return 0
        zselect -t 5
    done
    # Show what the shell printed, to make failures diagnosable.
    print -r -- "  --- pty output (last 400 chars) ---" >&2
    print -r -- "${T_OUT[-400,-1]}" | cat -v >&2
    return 1
}

# Start an interactive zsh on a pty: t_pty_start HOME [VAR=value ...]
t_pty_start() {
    local home="$1"; shift
    T_OUT=""
    zpty dz env -i HOME="$home" ZDOTDIR="$home" TERM=xterm-256color \
        PATH="$PATH" "$@" zsh -i
}
