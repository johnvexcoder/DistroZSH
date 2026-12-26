#!/usr/bin/env zsh
#
# scripts/bench.zsh - measure how long DistroZSH takes to show its prompt.
#
# Starts real interactive shells on a pseudo-terminal and measures the time
# from launch until the first prompt is on screen, which is what a user feels
# when opening a terminal. Two shells are compared:
#
#   baseline   zsh with a .zshrc that only sets a prompt
#   distrozsh  zsh with this repository's engine, compiled like install.sh
#              does it, in a throwaway $HOME
#
# Both include whatever the system's /etc/zsh* files do, so the difference
# between them is DistroZSH's own cost. Plugins load after the prompt by
# default and are therefore not part of the number (that is the point).
#
# Usage:
#   scripts/bench.zsh                    # 20 runs each, print the results
#   scripts/bench.zsh -n 50              # more runs
#   scripts/bench.zsh --max-overhead 60  # exit 1 if DistroZSH adds > 60 ms
#   scripts/bench.zsh --engine DIR       # benchmark another checkout/version
#
# Exit status: 0 ok, 1 budget exceeded, 2 a shell never showed its prompt.
#
emulate -L zsh
setopt extended_glob
zmodload zsh/zpty zsh/zselect zsh/datetime || exit 2

local -i runs=20
local max_overhead="" repo="${0:A:h:h}"
while (( $# )); do
    case "$1" in
        -n) runs="$2"; shift 2 ;;
        --max-overhead) max_overhead="$2"; shift 2 ;;
        --engine) repo="${2:A}"; shift 2 ;;
        -h|--help) sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) print -u2 "bench: unknown argument: $1"; exit 2 ;;
    esac
done

[[ -r "$repo/init.zsh" ]] || { print -u2 "bench: no init.zsh in $repo"; exit 2 }
local tmp
tmp="$(mktemp -d "${TMPDIR:-/tmp}/dzsh-bench.XXXXXXXX")" || exit 2
trap 'zpty -d bench 2>/dev/null; rm -rf -- "$tmp"' EXIT INT TERM

# Engine copy, compiled the way install.sh leaves an installation.
mkdir -p "$tmp/engine" "$tmp/home-dz" "$tmp/home-base"
cp -r "$repo"/init.zsh "$repo"/zsh "$repo"/themes "$repo"/layouts "$tmp/engine/"
local f
for f in "$tmp/engine"/init.zsh(N.) "$tmp/engine"/{zsh,themes,layouts}/*.zsh(N.); do
    zcompile -- "$f" 2>/dev/null
done
print -r -- "DISTROZSH_HOME='$tmp/engine'; source \$DISTROZSH_HOME/init.zsh" \
    > "$tmp/home-dz/.zshrc"
print -r -- "PS1='└─ '" > "$tmp/home-base/.zshrc"

# Time (ms) from launch to the first prompt; on $REPLY.
time_to_prompt() { # home
    local home="$1" out="" chunk fd start
    start=$EPOCHREALTIME
    zpty bench env -i HOME="$home" ZDOTDIR="$home" TERM=xterm-256color \
        PATH="$PATH" DISTROZSH_LAYOUT=kali zsh -i
    fd=$REPLY
    while (( EPOCHREALTIME - start < 10 )); do
        zselect -r "$fd" -t 100 || continue
        while zpty -rt bench chunk 2>/dev/null; do out+="$chunk"; done
        if [[ "$out" == *"Ignore insecure directories and continue"* ]]; then
            # compinit asks this on hosts with group-writable fpath
            # directories (first start only); answer as a user would.
            out="${out//Ignore insecure directories and continue/}"
            zpty -w -n bench "y"
            continue
        fi
        if [[ "$out" == *"└─"* ]]; then
            REPLY=$(( (EPOCHREALTIME - start) * 1000 ))
            zpty -w bench "exit"
            zpty -d bench
            return 0
        fi
    done
    zpty -d bench
    print -u2 "bench: no prompt within 10 s; the shell printed:"
    print -u2 -r -- "${out[-400,-1]}"
    return 1
}

# Median and minimum of the given numbers; on $reply.
stats() {
    local -a xs=( ${(on)@} )
    local -i n=${#xs}
    local median
    if (( n % 2 )); then
        median=${xs[n/2+1]}
    else
        median=$(( (xs[n/2] + xs[n/2+1]) / 2.0 ))
    fi
    reply=( $median ${xs[1]} )
}

local -a base dz
local -i i
# Warm-up: builds the completion dump and the dircolors cache, fills the
# page cache. Not counted.
time_to_prompt "$tmp/home-base" >/dev/null || exit 2
time_to_prompt "$tmp/home-dz" >/dev/null || exit 2
for (( i = 1; i <= runs; i++ )); do
    # Interleave the two shells so background noise hits both equally.
    time_to_prompt "$tmp/home-base" || exit 2; base+=( $REPLY )
    time_to_prompt "$tmp/home-dz"   || exit 2; dz+=( $REPLY )
done

stats $base; local base_med=$reply[1] base_min=$reply[2]
stats $dz;   local dz_med=$reply[1]   dz_min=$reply[2]
local overhead=$(( dz_med - base_med ))

printf 'Time to first prompt, %d runs each (median / fastest):\n' $runs
printf '  baseline zsh   %6.1f ms / %6.1f ms\n' $base_med $base_min
printf '  DistroZSH      %6.1f ms / %6.1f ms\n' $dz_med $dz_min
printf '  overhead       %6.1f ms\n' $overhead

if [[ -n "$max_overhead" ]]; then
    if (( overhead > max_overhead )); then
        printf 'FAIL: DistroZSH adds %.1f ms, budget is %s ms\n' $overhead "$max_overhead"
        exit 1
    fi
    printf 'OK: within the %s ms budget\n' "$max_overhead"
fi
exit 0
