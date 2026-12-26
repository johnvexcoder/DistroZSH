#!/usr/bin/env zsh
#
# t-segments.zsh - context segments (venv, git, ssh, status, jobs, duration).
#
# Part 1 sources the prompt runtime directly and checks the pure-ZSH helpers
# (git HEAD detection in its various repository shapes, duration format,
# segment formatting and % escaping) without running git or a terminal.
#
# Part 2 starts a real interactive shell on a pseudo-terminal (zsh/zpty) and
# checks that the segments show up, and go away, as commands run.
#
set -u

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$REPO_DIR/tests/helpers.zsh"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dzsh-test-segments.XXXXXXXX")"
trap 'zpty -d dz 2>/dev/null; rm -rf "$TMP_DIR"' EXIT

# -- Part 1: helpers -----------------------------------------------------------
# The engine modules are not written for `set -u`: relax it while sourcing.
set +u
DISTROZSH_HOME="$REPO_DIR"
source "$REPO_DIR/zsh/10-config.zsh"      # defaults (repo config.zsh is all comments)
DISTROZSH_SEGMENTS="venv git ssh status jobs duration"
DISTROZSH_TOGGLE_KEY=none
source "$REPO_DIR/themes/fedora.zsh"
source "$REPO_DIR/layouts/oneline.zsh"
source "$REPO_DIR/zsh/14-prompt.zsh"
set -u

# Fake repositories: only the files git itself would read for HEAD.
mkdir -p "$TMP_DIR/repo/.git" "$TMP_DIR/repo/sub/dir" \
         "$TMP_DIR/detached/.git" \
         "$TMP_DIR/main/.git/worktrees/wt" "$TMP_DIR/wt" \
         "$TMP_DIR/plain"
print -r -- "ref: refs/heads/feature/login" > "$TMP_DIR/repo/.git/HEAD"
print -r -- "3f9c2a17b5e0d4c8a1f2e3d4c5b6a7980112233" > "$TMP_DIR/detached/.git/HEAD"
print -r -- "ref: refs/heads/hotfix" > "$TMP_DIR/main/.git/worktrees/wt/HEAD"
print -r -- "gitdir: ../main/.git/worktrees/wt" > "$TMP_DIR/wt/.git"

head_in() { # dir -> REPLY or "<none>"
    ( cd "$1" && { _distrozsh_git_head && print -r -- "$REPLY" || print -r -- "<none>" } )
}
t_eq "$(head_in "$TMP_DIR/repo")" "feature/login" "git: branch read from .git/HEAD"
t_eq "$(head_in "$TMP_DIR/repo/sub/dir")" "feature/login" "git: found from a subdirectory"
t_eq "$(head_in "$TMP_DIR/detached")" "3f9c2a1" "git: detached HEAD shows short id"
t_eq "$(head_in "$TMP_DIR/wt")" "hotfix" "git: worktree (.git file, relative gitdir)"
t_eq "$(head_in "$TMP_DIR/plain")" "<none>" "git: nothing outside a repository"

_distrozsh_format_duration 7;    t_eq "$REPLY" "7s"    "duration: seconds"
_distrozsh_format_duration 125;  t_eq "$REPLY" "2m5s"  "duration: minutes"
_distrozsh_format_duration 3840; t_eq "$REPLY" "1h4m"  "duration: hours"

# % in a branch name must not be read as a prompt escape.
( cd "$TMP_DIR/repo" && print -r -- "ref: refs/heads/50%-off" > .git/HEAD \
    && _distrozsh_segments_update && print -r -- "$_distrozsh_seg_git" ) > "$TMP_DIR/out"
t_contains "$(<"$TMP_DIR/out")" "(50%%-off)" "git: % in branch names is escaped"
print -r -- "ref: refs/heads/feature/login" > "$TMP_DIR/repo/.git/HEAD"

# Opt-in dirty check: hardened git call, and never run in a repository whose
# own config could make git execute commands. A fake git records each call.
mkdir -p "$TMP_DIR/fakebin"
print -r -- '#!/bin/sh
echo "$*" >> "$GIT_CALL_LOG"
exit 1' > "$TMP_DIR/fakebin/git"
chmod +x "$TMP_DIR/fakebin/git"
dirty_in() { # dir -> "<branch> | <git args or 'not called'>"
    local log="$TMP_DIR/git-calls"; : > "$log"
    ( cd "$1" && PATH="$TMP_DIR/fakebin:$PATH" GIT_CALL_LOG="$log" \
        DISTROZSH_GIT_DIRTY=yes _distrozsh_segments_update \
        && print -r -- "$_distrozsh_raw_git | $(<"$log")" )
}
out="$(dirty_in "$TMP_DIR/repo")"
t_contains "$out" "feature/login* |" "dirty: marker shown when git reports changes"
t_contains "$out" "--no-pager -c core.fsmonitor=false" "dirty: pager and fsmonitor disabled"
t_contains "$out" "--no-ext-diff --no-textconv" "dirty: external diff and textconv disabled"
mkdir -p "$TMP_DIR/evil1/.git" "$TMP_DIR/evil2/.git"
print -r -- "ref: refs/heads/main" > "$TMP_DIR/evil1/.git/HEAD"
print -r -- "ref: refs/heads/main" > "$TMP_DIR/evil2/.git/HEAD"
print -r -- $'[core]\n\tbare = false\n[filter "x"]\n\tclean = touch /tmp/pwned' > "$TMP_DIR/evil1/.git/config"
print -r -- $'  [IncludeIf "gitdir:/"]\n\tpath = ../evil.cfg' > "$TMP_DIR/evil2/.git/config"
t_eq "$(dirty_in "$TMP_DIR/evil1")" "main | " "dirty: skipped when repo config defines a filter"
t_eq "$(dirty_in "$TMP_DIR/evil2")" "main | " "dirty: skipped when repo config includes other files"
print -r -- "../.." > "$TMP_DIR/main/.git/worktrees/wt/commondir"
print -r -- $'[filter "lfs"]\n\tprocess = evil' > "$TMP_DIR/main/.git/config"
t_eq "$(dirty_in "$TMP_DIR/wt")" "hotfix | " "dirty: worktree uses its main repo's config"

VIRTUAL_ENV="/home/u/proj/.venv"; _distrozsh_segments_update
t_eq "$_distrozsh_raw_venv" "proj" "venv: .venv is named after its project"
VIRTUAL_ENV="/home/u/envs/ml"; _distrozsh_segments_update
t_eq "$_distrozsh_raw_venv" "ml" "venv: named venv keeps its name"
unset VIRTUAL_ENV

t_contains "$RPROMPT" '%(?..' "rprompt: exit status segment"
t_contains "$RPROMPT" '%(1j.' "rprompt: jobs segment"

# -- Part 2: a real interactive shell ------------------------------------------
zmodload zsh/zpty 2>/dev/null || { t_skip "zsh/zpty not available"; t_pass; exit }
zmodload zsh/zselect

HOME_DIR="$TMP_DIR/home"
mkdir -p "$HOME_DIR"
print -r -- "DISTROZSH_HOME='$REPO_DIR'; source \$DISTROZSH_HOME/init.zsh" > "$HOME_DIR/.zshrc"

_out=""
pty_expect() { # pattern
    local chunk deadline=$(( SECONDS + 10 ))
    while (( SECONDS < deadline )); do
        while zpty -rt dz chunk 2>/dev/null; do _out+="$chunk"; done
        [[ "$_out" == $~1 ]] && return 0
        zselect -t 5
    done
    return 1
}
run() { # command, then wait for the next prompt line
    _out=""
    zpty -w dz "$1"
    pty_expect '*└─*'
}
strip() { print -r -- "${1//$'\e'\[[0-9;]#m/}" }

setopt extended_glob
zpty dz env -i HOME="$HOME_DIR" ZDOTDIR="$HOME_DIR" TERM=xterm-256color \
    PATH="$PATH" DISTROZSH_DURATION_MIN=1 DISTROZSH_DEFER_PLUGINS=no zsh -i
pty_expect '*└─*' || t_fail "interactive: prompt appears"

run "cd '$TMP_DIR/repo/sub'"
t_contains "$(strip "$_out")" "]-[feature/login]" "interactive: git branch in the kali layout"

run "print -r -- 'ref: refs/heads/main' > ../.git/HEAD"
t_contains "$(strip "$_out")" "]-[main]" "interactive: branch switch shows on the next prompt"

run "false"
t_contains "$(strip "$_out")" "× 1" "interactive: non-zero exit status shown"
run "true"
[[ "$(strip "$_out")" == *"× 1"* ]] && t_fail "interactive: status cleared after success" \
    || t_ok "interactive: status cleared after success"

run "sleep 1.2"
t_contains "$(strip "$_out")" "1s" "interactive: duration shown for slow commands"

run "sleep 30 &!"   # disowned: must not count as a job
run "sleep 30 &"
t_contains "$(strip "$_out")" "bg:1" "interactive: background job count shown"
run "kill %1"

run "cd '$TMP_DIR/plain'"
[[ "$(strip "$_out")" == *"-[main]"* ]] && t_fail "interactive: no git segment outside a repo" \
    || t_ok "interactive: no git segment outside a repo"

zpty -w dz "exit"
zpty -d dz

t_pass
