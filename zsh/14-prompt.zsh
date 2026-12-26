# =============================================================================
# DistroZSH - 14-prompt.zsh (prompt runtime)
# =============================================================================
#
# Renders the prompt once at load time (no subprocesses, no per-keyword
# overhead) and keeps the terminal title, the optional blank line before the
# prompt, and the layout toggle (Ctrl+X Ctrl+P by default) in sync.
#
# =============================================================================

# ---------------------------------------------------------------------------
# Terminal title
# ---------------------------------------------------------------------------
# Only set a title in terminals that understand the OSC-0 escape sequence.
# The title itself is interpolated at load time; %-escapes such as %n, %m and
# %~ are expanded by print -P on every precmd.
# ---------------------------------------------------------------------------
if [[ "$DISTROZSH_SET_TITLE" == "yes" ]]; then
    case "$TERM" in
        xterm*|rxvt*|Eterm|aterm|kterm|gnome*|alacritty|ptyxis*|konsole*)
            local _distrozsh_chroot_title=""
            if [[ -n "$debian_chroot" ]]; then
                _distrozsh_chroot_title="($debian_chroot)"
            fi
            TERM_TITLE=$'\e]0;'"${_distrozsh_chroot_title}%n@%m: %~"$'\a'
            unset _distrozsh_chroot_title
            ;;
        *)
            TERM_TITLE=""
            ;;
    esac
else
    TERM_TITLE=""
fi

# ---------------------------------------------------------------------------
# Context segments
# ---------------------------------------------------------------------------
# Small pieces of context that appear only when they matter, all computed in
# the shell itself (no subprocess per prompt, unless DISTROZSH_GIT_DIRTY=yes):
#
#   venv      active Python virtualenv                    (left, by layout)
#   git       current branch, read straight from .git/HEAD (left, by layout)
#   ssh       user@host instead of user over SSH           (left, by layout)
#   duration  run time of the last command if >= N seconds (right)
#   status    exit code of the last command if non-zero    (right)
#   jobs      number of background jobs, if any            (right)
#
# DISTROZSH_SEGMENTS lists the enabled segments (default: all of them).
#
# Layouts decide where the left segments go: they put ${_distrozsh_seg_venv}
# and ${_distrozsh_seg_git} in PROMPT (expanded at render time thanks to
# promptsubst) and set DISTROZSH_FMT_VENV / DISTROZSH_FMT_GIT, in which @@
# stands for the value. The right segments become RPROMPT for any layout that
# leaves RPROMPT empty. Only plain glyphs are used: no Nerd Fonts.
# ---------------------------------------------------------------------------
typeset -gA _DISTROZSH_SEG
() {
    local seg
    for seg in ${=DISTROZSH_SEGMENTS}; do
        _DISTROZSH_SEG[$seg]=1
    done
}
typeset -g _distrozsh_seg_venv="" _distrozsh_seg_git="" _distrozsh_seg_duration=""
typeset -g _distrozsh_raw_venv="" _distrozsh_raw_git=""

# Static for the whole session: are we on the far end of an SSH connection?
typeset -g _DISTROZSH_SSH=""
if (( ${+_DISTROZSH_SEG[ssh]} )) && [[ -n "${SSH_CONNECTION:-}${SSH_CLIENT:-}${SSH_TTY:-}" ]]; then
    _DISTROZSH_SSH=1
fi

# Right prompt: exit status and job count use native prompt escapes, which
# zsh evaluates itself at no cost; duration is filled in by precmd.
typeset -g _distrozsh_rprompt=""
(( ${+_DISTROZSH_SEG[duration]} )) && _distrozsh_rprompt+='${_distrozsh_seg_duration}'
(( ${+_DISTROZSH_SEG[status]} ))   && _distrozsh_rprompt+='%(?.. %F{red}× %?%f)'
(( ${+_DISTROZSH_SEG[jobs]} ))     && _distrozsh_rprompt+='%(1j. %F{yellow}bg:%j%f.)'

# Git: find the repository by walking up from $PWD (a few stat calls) and
# read HEAD with the `read` builtin. Handles worktrees and submodules, where
# .git is a file pointing at the real git directory. Branch name on $REPLY,
# or the short commit id on a detached HEAD.
typeset -g _distrozsh_git_dir=""
_distrozsh_git_head() {
    local dir="$PWD" gitdir="" line=""
    REPLY=""
    _distrozsh_git_dir=""
    while true; do
        if [[ -d "$dir/.git" ]]; then
            gitdir="$dir/.git"
            break
        elif [[ -f "$dir/.git" ]]; then
            { IFS= read -r line < "$dir/.git" } 2>/dev/null || return 1
            [[ "$line" == "gitdir: "* ]] || return 1
            gitdir="${line#gitdir: }"
            [[ "$gitdir" == /* ]] || gitdir="$dir/$gitdir"
            break
        fi
        [[ "$dir" == "/" || -z "$dir" ]] && return 1
        dir="${dir:h}"
    done
    { IFS= read -r line < "$gitdir/HEAD" } 2>/dev/null || return 1
    _distrozsh_git_dir="$gitdir"
    case "$line" in
        "ref: refs/heads/"*) REPLY="${line#ref: refs/heads/}" ;;
        "ref: "*)            REPLY="${line#ref: }" ;;
        *)                   REPLY="${line:0:7}" ;;
    esac
    [[ -n "$REPLY" ]]
}

# Opt-in dirty check safety. A repository's own .git/config can name
# programs that git runs on its behalf, so running `git diff` in a freshly
# cloned or unpacked repository could execute code from it. The call below
# overrides or disables every such hook a diff can reach (fsmonitor, pager,
# external diff, textconv), and this check refuses repositories whose own
# config defines filter drivers (clean/process filters run on diff) or pulls
# in other config files with include/includeIf. Your global ~/.gitconfig is
# trusted (e.g. git-lfs filters configured there keep working).
_distrozsh_git_config_trusted() { # gitdir
    setopt local_options extended_glob
    local gitdir="$1" common="$1" file line
    if [[ -r "$gitdir/commondir" ]]; then   # linked worktree
        { IFS= read -r common < "$gitdir/commondir" } 2>/dev/null || return 1
        [[ "$common" == /* ]] || common="$gitdir/$common"
    fi
    for file in "$common/config" "$gitdir/config.worktree"; do
        [[ -e "$file" ]] || continue
        [[ -r "$file" ]] || return 1
        for line in "${(@f)$(<"$file")}"; do
            [[ "$line" == (#i)[[:space:]]#\[[[:space:]]#(filter|include)* ]] && return 1
        done
    done
    return 0
}

# Human-friendly duration: 7s, 2m05s, 1h04m.
_distrozsh_format_duration() { # seconds
    local -i t=$1
    if (( t >= 3600 )); then
        REPLY="$(( t / 3600 ))h$(( t % 3600 / 60 ))m"
    elif (( t >= 60 )); then
        REPLY="$(( t / 60 ))m$(( t % 60 ))s"
    else
        REPLY="${t}s"
    fi
}

# Apply the active layout's formats to the raw values. Called from precmd,
# and from the layout toggle so a switch takes effect immediately.
_distrozsh_segments_format() {
    _distrozsh_seg_venv=""
    _distrozsh_seg_git=""
    if [[ -n "$_distrozsh_raw_venv" && -n "${DISTROZSH_FMT_VENV:-}" ]]; then
        _distrozsh_seg_venv="${DISTROZSH_FMT_VENV//@@/$_distrozsh_raw_venv}"
    fi
    if [[ -n "$_distrozsh_raw_git" && -n "${DISTROZSH_FMT_GIT:-}" ]]; then
        _distrozsh_seg_git="${DISTROZSH_FMT_GIT//@@/$_distrozsh_raw_git}"
    fi
}

zmodload -F zsh/datetime p:EPOCHREALTIME 2>/dev/null
typeset -g _distrozsh_cmd_start=""

_distrozsh_preexec() {
    _distrozsh_cmd_start="$EPOCHREALTIME"
}

_distrozsh_segments_update() {
    local REPLY

    # duration (only for commands that actually ran)
    _distrozsh_seg_duration=""
    if [[ -n "$_distrozsh_cmd_start" && -n "$EPOCHREALTIME" ]]; then
        local -i elapsed=$(( EPOCHREALTIME - _distrozsh_cmd_start ))
        if (( elapsed >= ${DISTROZSH_DURATION_MIN:-3} )); then
            _distrozsh_format_duration $elapsed
            _distrozsh_seg_duration=" %F{yellow}${REPLY}%f"
        fi
    fi
    _distrozsh_cmd_start=""

    # venv: ".venv" / ".env" inside a project are named after the project
    _distrozsh_raw_venv=""
    if (( ${+_DISTROZSH_SEG[venv]} )) && [[ -n "${VIRTUAL_ENV:-}" ]]; then
        _distrozsh_raw_venv="${VIRTUAL_ENV:t}"
        [[ "$_distrozsh_raw_venv" == .* ]] && _distrozsh_raw_venv="${VIRTUAL_ENV:h:t}"
        _distrozsh_raw_venv="${_distrozsh_raw_venv//\%/%%}"
    fi

    # git
    _distrozsh_raw_git=""
    if (( ${+_DISTROZSH_SEG[git]} )) && _distrozsh_git_head; then
        _distrozsh_raw_git="${REPLY//\%/%%}"
        if [[ "${DISTROZSH_GIT_DIRTY:-no}" == "yes" ]] \
            && _distrozsh_git_config_trusted "$_distrozsh_git_dir"; then
            # Exit 1 = differences from HEAD (staged or not). Anything else
            # (no commits yet, git missing, untrusted owner, ...) shows no
            # marker. See _distrozsh_git_config_trusted for the hardening.
            GIT_OPTIONAL_LOCKS=0 command git --no-pager \
                -c core.fsmonitor=false -c core.untrackedCache=false \
                diff --no-ext-diff --no-textconv --quiet --ignore-submodules \
                HEAD -- >/dev/null 2>&1
            (( $? == 1 )) && _distrozsh_raw_git+="*"
        fi
    fi

    _distrozsh_segments_format
}

# ---------------------------------------------------------------------------
# precmd hook: keep the terminal title fresh and print an optional blank line
# ---------------------------------------------------------------------------
# Registered through add-zsh-hook instead of defining precmd() directly, so
# hooks from the user, direnv, conda, vte.sh, ... keep working alongside it.
# ---------------------------------------------------------------------------
_distrozsh_precmd() {
    _distrozsh_segments_update

    if [[ -n "$TERM_TITLE" ]]; then
        print -Pnr -- "$TERM_TITLE"
    fi

    if [[ "$DISTROZSH_NEWLINE_BEFORE_PROMPT" == "yes" ]]; then
        if [[ -z "$_DISTROZSH_NEW_LINE_BEFORE_PROMPT" ]]; then
            _DISTROZSH_NEW_LINE_BEFORE_PROMPT=1
        else
            print ""
        fi
    fi
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _distrozsh_precmd
add-zsh-hook preexec _distrozsh_preexec

# ---------------------------------------------------------------------------
# Prompt render: the layout builds PROMPT (and maybe RPROMPT); layouts that
# leave RPROMPT empty get the shared right-hand segments.
# ---------------------------------------------------------------------------
_distrozsh_render_prompt() {
    _distrozsh_prompt
    [[ -z "$RPROMPT" ]] && RPROMPT="$_distrozsh_rprompt"
    _distrozsh_segments_format
}

_distrozsh_render_prompt

# ---------------------------------------------------------------------------
# Layout toggle: switch between the active layout and oneline
# ---------------------------------------------------------------------------
# Bound to DISTROZSH_TOGGLE_KEY (default Ctrl+X Ctrl+P). Plain Ctrl+P is left
# alone: in emacs mode it is "previous history line", which many people use
# constantly. Set DISTROZSH_TOGGLE_KEY='^P' in config.zsh for the old
# behaviour, or DISTROZSH_TOGGLE_KEY=none to disable the binding.
# ---------------------------------------------------------------------------
_toggle_oneline_prompt() {
    if [[ "$DISTROZSH_LAYOUT" == "oneline" ]]; then
        DISTROZSH_LAYOUT="${_DISTROZSH_PREV_LAYOUT:-kali}"
        source "$DISTROZSH_HOME/layouts/$DISTROZSH_LAYOUT.zsh"
    else
        _DISTROZSH_PREV_LAYOUT="$DISTROZSH_LAYOUT"
        DISTROZSH_LAYOUT="oneline"
        source "$DISTROZSH_HOME/layouts/oneline.zsh"
    fi
    _distrozsh_render_prompt
    zle reset-prompt
}

zle -N _toggle_oneline_prompt
if [[ "${DISTROZSH_TOGGLE_KEY:=^X^P}" != "none" ]]; then
    bindkey "$DISTROZSH_TOGGLE_KEY" _toggle_oneline_prompt
fi
