#!/usr/bin/env zsh
#
# t-command-not-found.zsh - built-in command-not-found fallback.
#
# Sources zsh/26-command-not-found.zsh with a fixture $PATH in the sandbox and
# checks the behaviour of every DISTROZSH_COMMAND_NOT_FOUND mode.
#
set -u

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$REPO_DIR/tests/helpers.zsh"

CNF_MODULE="$REPO_DIR/zsh/26-command-not-found.zsh"
DISTROZSH_PKG_MANAGER="dnf"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dzsh-test-cnf.XXXXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/bin"
for cmd_name in git globzilla great this that then; do
    printf '#!/bin/sh\n# %s\n' "$cmd_name" > "$TMP_DIR/bin/$cmd_name"
    chmod +x "$TMP_DIR/bin/$cmd_name"
done

# Give zsh a command hash containing the fixture binaries.
path=("$TMP_DIR/bin" $path)
rehash

# -- mode: builtin -----------------------------------------------------------
DISTROZSH_COMMAND_NOT_FOUND="builtin"
DISTROZSH_COMMAND_CORRECTION=yes      # exercise the '[' safe-path with correction on
source "$CNF_MODULE"

(( $+functions[command_not_found_handler] )) || t_fail "builtin: handler is defined"
out="$(command_not_found_handler gti 2>&1)"
rc=$?
t_eq "$rc" "127" "builtin: handler returns 127"
t_contains "$out" "command not found: gti" "builtin: prints the classic error"
t_contains "$out" "git" "builtin: suggests adjacent-transposition typo"
t_contains "$out" "sudo dnf install gti" "builtin: prints package-manager hint"
if [[ "$out" == *"bad output format"* ]]; then
    t_fail "builtin: no arithmetic/format errors for '[' on PATH"
fi

# -- engine internals: results on $REPLY, no subshells ------------------------
_distrozsh_cnf_within1 kitten sitten && t_ok "within1: one substitution" || t_fail "within1: one substitution"
_distrozsh_cnf_within1 kitten sittin && t_fail "within1: two edits rejected" || t_ok "within1: two edits rejected"
_distrozsh_cnf_within2 kitten sittin && t_ok "within2: two edits" || t_fail "within2: two edits"
_distrozsh_cnf_within2 kitten sitting && t_fail "within2: three edits rejected" || t_ok "within2: three edits rejected"
_distrozsh_cnf_is_swap gti git    && t_ok "swap: gti/git" || t_fail "swap: gti/git"
_distrozsh_cnf_is_swap abcd badc  && t_fail "swap: two swaps rejected" || t_ok "swap: two swaps rejected"
_distrozsh_cnf_suggest thta
t_eq "$REPLY" "that" "suggest: result returned on \$REPLY"

# -- suggestions match a brute-force reference -------------------------------
# Exact Levenshtein (dynamic programming), written independently of the
# engine, plus the swap rule. Random typos of random commands, over a small
# alphabet so near-misses are common. Catches any over-eager pre-filter.
ref_lev() { # a b -> REPLY
    local a="$1" b="$2"; local -i m=${#a} n=${#b} i j c v
    local -a prev row; prev=( {0..$n} )
    for (( i = 1; i <= m; i++ )); do
        row=( $i )
        for (( j = 1; j <= n; j++ )); do
            c=$(( ${${a[i]:#${b[j]}}:+1} + 0 ))
            v=$(( row[j] + 1 )); (( prev[j+1] + 1 < v )) && v=$(( prev[j+1] + 1 ))
            (( prev[j] + c < v )) && v=$(( prev[j] + c )); row[j+1]=$v
        done
        prev=( "${row[@]}" )
    done
    REPLY=$prev[n+1]
}
ref_suggest() { # cmd -> REPLY
    local cmd="$1" cand; local -i thr=2; local -a out
    (( ${#cmd} <= 4 )) && thr=1
    for cand in ${(ok)commands}; do
        [[ "$cand[1]" == "$cmd[1]" && "$cand" != "$cmd" ]] || continue
        ref_lev "$cmd" "$cand"
        if (( REPLY <= thr )) || _distrozsh_cnf_is_swap "$cmd" "$cand"; then
            out+=( "$cand" ); (( ${#out} >= 5 )) && break
        fi
    done
    REPLY="${(j:, :)out}"
}
() {
    local saved_path=( $path ) alphabet=abcd word typo got want
    local -a words; local -i i k pos
    path=(); hash -r
    RANDOM=7
    for (( i = 0; i < 150; i++ )); do
        word=""; repeat $(( RANDOM % 7 + 2 )) word+="$alphabet[RANDOM % 4 + 1]"
        words+=( "$word" ); hash "$word"=/bin/true
    done
    local -i bad=0 n=0
    for (( n = 0; n < 200; n++ )); do
        typo="$words[RANDOM % ${#words} + 1]"
        repeat $(( RANDOM % 3 )); do            # 0-2 random edits
            pos=$(( RANDOM % (${#typo} + 1) ))
            case $(( RANDOM % 3 )) in
                0) typo="${typo:0:$pos}$alphabet[RANDOM % 4 + 1]${typo:$pos}" ;;
                1) (( ${#typo} > 1 )) && typo="${typo:0:$pos}${typo:$((pos+1))}" ;;
                2) typo="${typo:0:$pos}$alphabet[RANDOM % 4 + 1]${typo:$((pos+1))}" ;;
            esac
        done
        _distrozsh_cnf_suggest "$typo"; got="$REPLY"
        ref_suggest "$typo"; want="$REPLY"
        if [[ "$got" != "$want" ]]; then
            (( bad++ < 3 )) && t_fail "suggest: '$typo' gave '$got', reference '$want'"
        fi
    done
    (( bad == 0 )) && t_ok "suggest: matches brute-force reference on $n random typos"
    path=( $saved_path ); hash -r
}

# -- speed: no per-candidate subshells, cheap pre-filters ---------------------
# Worst case for the scan: thousands of commands sharing the typo's first
# letter and length. v2.1.0 took ~17 s here, an early 2.2 rewrite ~1.4 s;
# now a few ms. The budget is generous so slow CI machines never flake.
() {
    zmodload zsh/datetime
    local saved_path=( $path ); local -i i; local t elapsed
    path=(); hash -r
    for (( i = 0; i < 3000; i++ )); do hash "s$(( 100000000 + i * 7919 ))"=/bin/true; done
    hash systemctl=/bin/true
    t=$EPOCHREALTIME
    _distrozsh_cnf_suggest systemctll
    elapsed=$(( (EPOCHREALTIME - t) * 1000 ))
    t_eq "$REPLY" "systemctl" "speed: correct suggestion among 3000 look-alikes"
    if (( elapsed < 300 )); then
        t_ok "speed: worst-case scan in ${elapsed%.*} ms (budget 300 ms)"
    else
        t_fail "speed: worst-case scan took ${elapsed%.*} ms (budget 300 ms)"
    fi
    path=( $saved_path ); hash -r
}

out="$(command_not_found_handler gobuster 2>&1)"
t_contains "$out" "gobuster" "builtin: no-suggestion path still prints the command"

# -- mode: off ---------------------------------------------------------------
unset -f command_not_found_handler 2>/dev/null || true
DISTROZSH_COMMAND_NOT_FOUND="off"
DISTROZSH_COMMAND_CORRECTION="no"
source "$CNF_MODULE"
if (( $+functions[command_not_found_handler])); then
    t_fail "off: leaves no handler behind"
else
    t_ok "off: leaves no handler behind"
fi

# -- mode: auto --------------------------------------------------------------
# A handler must always be present (distribution one, or the built-in
# fallback when the host ships none).
unset -f command_not_found_handler 2>/dev/null || true
DISTROZSH_COMMAND_NOT_FOUND="auto"
source "$CNF_MODULE"
t_true '(( $+functions[command_not_found_handler] ))' "auto: a handler is always installed"

t_pass