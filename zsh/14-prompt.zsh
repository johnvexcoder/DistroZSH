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
# precmd hook: keep the terminal title fresh and print an optional blank line
# ---------------------------------------------------------------------------
# Registered through add-zsh-hook instead of defining precmd() directly, so
# hooks from the user, direnv, conda, vte.sh, ... keep working alongside it.
# ---------------------------------------------------------------------------
_distrozsh_precmd() {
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

# ---------------------------------------------------------------------------
# Initial prompt render
# ---------------------------------------------------------------------------
_distrozsh_prompt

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
    _distrozsh_prompt
    zle reset-prompt
}

zle -N _toggle_oneline_prompt
if [[ "${DISTROZSH_TOGGLE_KEY:=^X^P}" != "none" ]]; then
    bindkey "$DISTROZSH_TOGGLE_KEY" _toggle_oneline_prompt
fi
