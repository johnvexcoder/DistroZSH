# =============================================================================
# DistroZSH - 26-command-not-found.zsh (command-not-found handling)
# =============================================================================
#
# Makes the classic
#
#     zsh: command not found: foobar
#
# dead end useful instead of a dead end. When you mistype a command (typo) or
# run something a package provides but is not installed, DistroZSH now gives
# you:
#
#   * the active distribution's own command-not-found handler whenever one is
#     available (Debian/Ubuntu command-not-found, Arch pkgfile, Fedora/RHEL
#     PackageKit, ...), because it knows the packages better than we ever will;
#   * otherwise a fast, native-ZSH fallback that:
#       - prints a clear one-line error (never a silent prompt),
#       - suggests close matches from $PATH ("Did you mean ... ?"),
#       - prints a package-manager hint so you can install the real thing;
#   * optional interactive command spell correction (`setopt correct`).
#
# Configuration (in $DISTROZSH_HOME/config.zsh):
#
#   DISTROZSH_COMMAND_NOT_FOUND=auto
#       auto     distribution handler first, built-in fallback second (default)
#       distro   only ever load the distribution's own handler
#       builtin  always use the built-in fallback
#       off      do nothing (stock zsh behaviour)
#
#   DISTROZSH_COMMAND_CORRECTION=yes
#       yes      enable zsh's interactive command spell correction
#       no       keep stock zsh behaviour
#
# No frameworks, no extra packages: every fallback feature is native ZSH.
#
# =============================================================================

# ---------------------------------------------------------------------------
# User configuration (defaults may be overridden in config.zsh)
# ---------------------------------------------------------------------------
: "${DISTROZSH_COMMAND_NOT_FOUND:=auto}"
: "${DISTROZSH_COMMAND_CORRECTION:=yes}"

# ---------------------------------------------------------------------------
# zsh built-in command spell correction (interactive y/n/e prompt)
# ---------------------------------------------------------------------------
if [[ "$DISTROZSH_COMMAND_CORRECTION" == "yes" ]]; then
    setopt correct
fi

# ---------------------------------------------------------------------------
# Bounded edit distance: is b within k edits of a? (native ZSH, k = 1 or 2)
# ---------------------------------------------------------------------------
# Suggestions only ever need "distance <= 1" or "<= 2", which is far cheaper
# to answer than computing the exact Levenshtein distance: skip the common
# prefix, then at the first mismatch the only options are a substitution,
# a deletion or an insertion, and for k = 1 each is a single whole-string
# comparison. No table, no arithmetic per character pair. This keeps the
# scan fast even when thousands of commands share the typo's first letter
# and length.
# ---------------------------------------------------------------------------
_distrozsh_cnf_within1() { # a b -> 0 if edit distance <= 1
    local a="$1" b="$2"
    local -i i=1 la=${#1} lb=${#2}
    (( la - lb > 1 || lb - la > 1 )) && return 1
    while (( i <= la && i <= lb )) && [[ "$a[i]" == "$b[i]" ]]; do
        (( i++ ))
    done
    (( i > la || i > lb )) && return 0       # only a length difference left
    # mismatch at i (1-based): ${x:i} is the rest after it, ${x:i-1} from it
    [[ "${a:$i}" == "${b:$i}" \
        || "${a:$i}" == "${b:$((i-1))}" \
        || "${a:$((i-1))}" == "${b:$i}" ]]
}

_distrozsh_cnf_within2() { # a b -> 0 if edit distance <= 2
    local a="$1" b="$2"
    local -i i=1 la=${#1} lb=${#2}
    (( la - lb > 2 || lb - la > 2 )) && return 1
    while (( i <= la && i <= lb )) && [[ "$a[i]" == "$b[i]" ]]; do
        (( i++ ))
    done
    (( i > la || i > lb )) && return 0
    _distrozsh_cnf_within1 "${a:$i}" "${b:$i}" \
        || _distrozsh_cnf_within1 "${a:$i}" "${b:$((i-1))}" \
        || _distrozsh_cnf_within1 "${a:$((i-1))}" "${b:$i}"
}

# ---------------------------------------------------------------------------
# Adjacent-transposition test: is b equal to a with one neighbouring pair
# swapped? ("gti" vs "git", "taht" vs "that"). Levenshtein counts a swap as
# distance 2, but swapped letters are the most common real-world typo, so a
# one-swap difference is treated as a near match too.
# ---------------------------------------------------------------------------
_distrozsh_cnf_is_swap() { # a b
    emulate -L zsh
    local a="$1" b="$2"
    local -i i
    (( ${#a} == ${#b} )) || return 1
    for (( i = 1; i < ${#a}; i++ )); do
        [[ "$a[i]" == "$b[i]" ]] && continue
        # First difference: it must be a swap of this pair and nothing else.
        [[ "$a[i]" == "$b[i+1]" && "$a[i+1]" == "$b[i]" \
            && "${a:$((i+1))}" == "${b:$((i+1))}" ]]
        return
    done
    return 1
}

# ---------------------------------------------------------------------------
# Suggest close matches from $PATH (up to 5, same first letter, small edit
# distance). Returns a comma-separated list on $REPLY.
#
# Runs entirely in the current shell: no subshells, no external commands.
# Candidates are narrowed down by zsh's own (C) pattern matching before any
# zsh code looks at them:
#
#   1. same first letter          ${(k)commands[(I)c*]}
#   2. contains one of 3 pieces   a typo of up to two edits (a swapped pair
#      of the typo, unchanged     is two edits) can touch at most two of three
#                                 pieces, so a real match keeps one intact
#
# so only a handful reach the length test and the bounded edit-distance check.
# ---------------------------------------------------------------------------
_distrozsh_cnf_suggest() { # command
    emulate -L zsh
    local cmd="$1"
    local -i len=${#cmd} threshold=2 clen
    REPLY=""
    (( len )) || return 1
    (( len <= 4 )) && threshold=1
    local -a suggestions candidates pieces
    local candidate
    # Split the typo into up to 3 pieces (fewer for 1-2 letter typos).
    local -i parts=$(( len < 3 ? len : 3 )) j start size
    for (( j = 0; j < parts; j++ )); do
        start=$(( j * len / parts ))
        size=$(( (j + 1) * len / parts - start ))
        pieces+=( "*${(b)cmd:$start:$size}*" )
    done
    # (b) quotes pattern characters, so a typo such as "[[" stays literal.
    # (o) sorts, so suggestions are stable across runs.
    candidates=( ${(ok)commands[(I)${(b)cmd[1]}*]} )
    candidates=( ${(M)candidates:#(${(j:|:)~pieces})} )
    for candidate in "${candidates[@]}"; do
        [[ "$candidate" == */* || "$candidate" == "$cmd" ]] && continue
        clen=${#candidate}
        (( clen - len > threshold || len - clen > threshold )) && continue
        if (( threshold == 1 )); then
            # Short commands: one edit, or one swapped pair (a swap is two
            # edits, but it is the most common typo of all).
            _distrozsh_cnf_within1 "$cmd" "$candidate" \
                || { (( clen == len )) && _distrozsh_cnf_is_swap "$cmd" "$candidate" } \
                || continue
        else
            # Two edits already include every single swap.
            _distrozsh_cnf_within2 "$cmd" "$candidate" || continue
        fi
        suggestions+=("$candidate")
        (( ${#suggestions} >= 5 )) && break
    done
    (( ${#suggestions} )) || { REPLY=""; return 1 }
    REPLY="${(j:, :)suggestions}"
}

# ---------------------------------------------------------------------------
# Package-manager hint: what would you install to get this command?
# Result on $REPLY (one or more lines).
# ---------------------------------------------------------------------------
_distrozsh_cnf_pkg_tip() { # command
    local cmd="$1"
    REPLY=""
    [[ -z "$cmd" ]] && return 1
    case "${DISTROZSH_PKG_MANAGER:-}" in
        dnf)
            REPLY="      Try: sudo dnf install $cmd"$'\n'"      or:  dnf provides \"*/bin/$cmd\""
            ;;
        apt)
            REPLY="      Try: sudo apt install $cmd"$'\n'"      or:  apt-file search \"*/bin/$cmd\""
            ;;
        pacman)
            REPLY="      Try: sudo pacman -S $cmd"$'\n'"      or:  pkgfile -b $cmd"
            ;;
        zypper)
            REPLY="      Try: sudo zypper install $cmd"$'\n'"      or:  zypper search $cmd"
            ;;
        *) return 1 ;;
    esac
}

# ---------------------------------------------------------------------------
# Built-in fallback handler (used when no distribution handler exists)
# ---------------------------------------------------------------------------
_distrozsh_cnf_handler() {
    local cmd="${1:-}"
    local REPLY
    print -r -- "zsh: command not found: $cmd" >&2
    if _distrozsh_cnf_suggest "$cmd"; then
        print -r -- "  Did you mean one of these?" >&2
        print -r -- "      $REPLY" >&2
    fi
    if _distrozsh_cnf_pkg_tip "$cmd"; then
        print -r -- "  Hint: this command may be provided by a package that is not installed." >&2
        print -r -- "$REPLY" >&2
    fi
    return 127
}

# ---------------------------------------------------------------------------
# Load the distribution's own command-not-found handler when available
# ---------------------------------------------------------------------------
_distrozsh_load_distro_cnf() {
    local candidate
    for candidate in \
        /etc/zsh_command_not_found \
        /usr/share/doc/pkgfile/command_not_found.zsh \
        /usr/share/zsh/site-functions/command-not-found \
        /usr/share/zsh/site-functions/command_not_found; do
        if [[ -r "$candidate" ]]; then
            source "$candidate"
            return 0
        fi
    done
    # Binary-only handlers: distributions that ship no zsh script but do ship
    # an executable (Fedora/RHEL PackageKit, Debian-family command-not-found).
    if [[ -x /usr/libexec/pk-command-not-found ]]; then
        command_not_found_handler() { /usr/libexec/pk-command-not-found "$*" }
        return 0
    fi
    if [[ -x /usr/lib/command-not-found ]]; then
        command_not_found_handler() { /usr/lib/command-not-found -- "$@" }
        return 0
    fi
    return 1
}

# ---------------------------------------------------------------------------
# Wire everything together per DISTROZSH_COMMAND_NOT_FOUND
# ---------------------------------------------------------------------------
case "$DISTROZSH_COMMAND_NOT_FOUND" in
    off)
        : ;;
    builtin)
        command_not_found_handler() { _distrozsh_cnf_handler "$@" }
        ;;
    distro)
        _distrozsh_load_distro_cnf
        ;;
    auto|*)
        _distrozsh_load_distro_cnf
        if (( ! $+functions[command_not_found_handler] )); then
            command_not_found_handler() { _distrozsh_cnf_handler "$@" }
        fi
        ;;
esac

# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------
unset -f _distrozsh_load_distro_cnf