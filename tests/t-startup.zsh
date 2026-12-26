#!/usr/bin/env zsh
#
# t-startup.zsh - startup performance features, checked end to end.
#
# Starts a real interactive zsh on a pseudo-terminal (zsh/zpty) with the
# repository as DISTROZSH_HOME and a throwaway $HOME, then checks:
#
#   * the prompt appears;
#   * plugins are loaded right after the first prompt (deferred) or before it
#     (DISTROZSH_DEFER_PLUGINS=no), and both modes end up fully working;
#   * the precmd hook, toggle key and per-keystroke tuning are in place;
#   * the completion dump is compiled and dircolors output is cached.
#
# Plugin checks are skipped when the distribution plugins are not installed.
#
set -u

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$REPO_DIR/tests/helpers.zsh"

zmodload zsh/zpty 2>/dev/null || { t_skip "zsh/zpty not available"; t_pass; exit }
zmodload zsh/zselect

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dzsh-test-startup.XXXXXXXX")"
trap 'zpty -d dz 2>/dev/null; rm -rf "$TMP_DIR"' EXIT

print -r -- "DISTROZSH_HOME='$REPO_DIR'; source \$DISTROZSH_HOME/init.zsh" > "$TMP_DIR/.zshrc"

has_plugins=0
for d in /usr/share /usr/share/zsh/plugins /usr/share/zsh/site-contrib; do
    [[ -r $d/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && has_plugins=1
done

# Read from the pty until the accumulated output matches $1, or 10 s pass.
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

# Start an interactive shell, wait for the prompt, query its state.
# Sets $state to the "STATE ..." line printed by the shell.
state=""
start_and_query() { # extra env assignments...
    _out=""; state=""
    zpty dz env -i HOME="$TMP_DIR" ZDOTDIR="$TMP_DIR" TERM=xterm-256color \
        PATH="$PATH" "$@" zsh -i
    if ! pty_expect '*└─*'; then
        t_fail "prompt appears ($*)"
        zpty -d dz; return 1
    fi
    t_ok "prompt appears ($*)"
    # "S""TATE" keeps the echoed command line from matching the pattern.
    zpty -w dz 'print -r -- "S""TATE hl=${+functions[_zsh_highlight]} as=${+functions[_zsh_autosuggest_start]} hls=${(j:,:)ZSH_HIGHLIGHT_HIGHLIGHTERS} rebind=${+ZSH_AUTOSUGGEST_MANUAL_REBIND} max=$ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE hooks=${(j:,:)precmd_functions} key=${$(bindkey "^X^P")#* } ctrlp=${$(bindkey "^P")#* } END"'
    if pty_expect '*STATE hl=*END*'; then
        state="${${_out##*STATE }%%END*}"
    else
        t_fail "shell answers the state query ($*)"
    fi
    zpty -w dz 'exit'
    zpty -d dz
}

# -- deferred plugin loading (default) ---------------------------------------
start_and_query
t_contains "$state" "_distrozsh_precmd" "precmd hook registered via add-zsh-hook"
t_contains "$state" "key=_toggle_oneline_prompt" "Ctrl+X Ctrl+P toggles the layout"
t_contains "$state" "ctrlp=up-line-or-history" "Ctrl+P is left as previous-history"
if (( has_plugins )); then
    t_contains "$state" "hl=1" "deferred: syntax highlighting loaded after the prompt"
    t_contains "$state" "as=1" "deferred: autosuggestions loaded after the prompt"
    t_contains "$state" "hls=main,brackets " "highlighters limited to main + brackets"
    t_contains "$state" "rebind=1" "autosuggest manual rebind enabled"
    t_contains "$state" "max=40" "autosuggest buffer limit set"
else
    t_skip "plugins not installed: plugin checks skipped"
fi

# -- immediate plugin loading --------------------------------------------------
start_and_query DISTROZSH_DEFER_PLUGINS=no
if (( has_plugins )); then
    t_contains "$state" "hl=1" "no defer: syntax highlighting loaded"
    t_contains "$state" "as=1" "no defer: autosuggestions loaded"
fi

# -- caches written by the runs above -----------------------------------------
t_true '[[ -s "$TMP_DIR/.cache/zcompdump.zwc" ]]' "completion dump is compiled (.zwc)"
if [[ -x /usr/bin/dircolors ]]; then
    t_true '[[ -s "$TMP_DIR/.cache/distrozsh/dircolors-xterm-256color.zsh" ]]' \
        "dircolors output is cached per terminal type"
fi

t_pass
