# =============================================================================
# DistroZSH - 25-plugins.zsh (standalone distribution plugins)
# =============================================================================
#
# DistroZSH only loads the standalone plugins officially shipped by Linux
# distributions:
#
#   * zsh-autosuggestions      history-based inline suggestions
#   * zsh-syntax-highlighting  syntax highlighting as you type
#
# No frameworks (Oh My Zsh, Prezto, Zinit, Zplug, Powerlevel10k, ...) are ever
# loaded. Both plugins are sourced from wherever the distribution installs
# them, because the path differs between families:
#
#   Debian/Fedora/Kali   /usr/share/{plugin}/{plugin}.zsh
#   Arch                 /usr/share/zsh/plugins/{plugin}/{plugin}.zsh
#   openSUSE             /usr/share/zsh/site-contrib/{plugin}/{plugin}.zsh
#
# =============================================================================

# ---------------------------------------------------------------------------
# Plugin loader: source a plugin from the first candidate path that exists
# ---------------------------------------------------------------------------
_distrozsh_source_plugin() { # name file
    local name="$1"
    local file="$2"
    local candidate
    for candidate in \
        "/usr/share/${name}/${file}" \
        "/usr/share/zsh/plugins/${name}/${file}" \
        "/usr/share/zsh/site-contrib/${name}/${file}"; do
        if [[ -r "$candidate" ]]; then
            source "$candidate"
            return 0
        fi
    done
    return 1
}

# ---------------------------------------------------------------------------
# Per-keystroke tuning (set before the plugins load; config.zsh may override)
# ---------------------------------------------------------------------------
# Both plugins run on every keystroke, so their per-keystroke work matters
# more than their load time:
#
#   ZSH_HIGHLIGHT_MAXLENGTH          skip highlighting very long buffers
#   ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE  stop suggesting for long buffers
#   ZSH_AUTOSUGGEST_MANUAL_REBIND    bind widgets once instead of re-wrapping
#                                    every widget before every prompt
#
# MANUAL_REBIND means widgets created after the plugins load are not wrapped
# for autosuggestions. Every DistroZSH widget, and anything defined in
# config.zsh, exists before then, so this only affects widgets created later
# by hand in a running shell.
# ---------------------------------------------------------------------------
: "${ZSH_HIGHLIGHT_MAXLENGTH:=300}"
: "${ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE:=40}"
: "${ZSH_AUTOSUGGEST_MANUAL_REBIND:=1}"

# ---------------------------------------------------------------------------
# Load both plugins and apply the DistroZSH styles
# ---------------------------------------------------------------------------
_distrozsh_load_plugins() {
    # ---------------------------------------------------------------------------
    # zsh-syntax-highlighting
    # ---------------------------------------------------------------------------
    if _distrozsh_source_plugin zsh-syntax-highlighting zsh-syntax-highlighting.zsh; then
        # main + brackets only: 'pattern' costs time on every keystroke and
        # DistroZSH defines no patterns for it.
        ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
        ZSH_HIGHLIGHT_STYLES[default]=none
        ZSH_HIGHLIGHT_STYLES[unknown-token]=underline
        ZSH_HIGHLIGHT_STYLES[reserved-word]=fg=cyan,bold
        ZSH_HIGHLIGHT_STYLES[suffix-alias]=fg=green,underline
        ZSH_HIGHLIGHT_STYLES[global-alias]=fg=green,bold
        ZSH_HIGHLIGHT_STYLES[precommand]=fg=green,underline
        ZSH_HIGHLIGHT_STYLES[commandseparator]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[autodirectory]=fg=green,underline
        ZSH_HIGHLIGHT_STYLES[path]=bold
        ZSH_HIGHLIGHT_STYLES[path_pathseparator]=
        ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]=
        ZSH_HIGHLIGHT_STYLES[globbing]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[history-expansion]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[command-substitution]=none
        ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[process-substitution]=none
        ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[single-hyphen-option]=fg=green
        ZSH_HIGHLIGHT_STYLES[double-hyphen-option]=fg=green
        ZSH_HIGHLIGHT_STYLES[back-quoted-argument]=none
        ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[single-quoted-argument]=fg=yellow
        ZSH_HIGHLIGHT_STYLES[double-quoted-argument]=fg=yellow
        ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]=fg=yellow
        ZSH_HIGHLIGHT_STYLES[rc-quote]=fg=magenta
        ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[assign]=none
        ZSH_HIGHLIGHT_STYLES[redirection]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[comment]=fg=black,bold
        ZSH_HIGHLIGHT_STYLES[named-fd]=none
        ZSH_HIGHLIGHT_STYLES[numeric-fd]=none
        ZSH_HIGHLIGHT_STYLES[arg0]=fg=cyan
        ZSH_HIGHLIGHT_STYLES[bracket-error]=fg=red,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-1]=fg=blue,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-2]=fg=green,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-3]=fg=magenta,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-4]=fg=yellow,bold
        ZSH_HIGHLIGHT_STYLES[bracket-level-5]=fg=cyan,bold
        ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]=standout
    fi

    # ---------------------------------------------------------------------------
    # zsh-autosuggestions
    # ---------------------------------------------------------------------------
    if _distrozsh_source_plugin zsh-autosuggestions zsh-autosuggestions.zsh; then
        ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
    fi

    unfunction _distrozsh_source_plugin
}

# ---------------------------------------------------------------------------
# Deferred loading (DISTROZSH_DEFER_PLUGINS=yes, the default)
# ---------------------------------------------------------------------------
# Loading the plugins is the most expensive part of startup (~15-30 ms, most
# of it zsh-syntax-highlighting reading its highlighters). None of it is
# needed to draw the prompt, so it is moved to just after the first prompt:
#
#   1. open /dev/null, which is always "ready to read";
#   2. register it with `zle -F -w`: zle calls the handler widget as soon as
#      it is idle waiting for input, i.e. right after the prompt is drawn;
#   3. the handler unregisters itself, loads the plugins and starts
#      autosuggestions (whose own precmd hook has already been missed).
#
# The prompt therefore appears without waiting for the plugins, and they are
# ready a few milliseconds later, normally before the first key is pressed.
# No external process and no third-party loader are involved.
#
# Non-interactive shells and shells without zle load the plugins right away,
# exactly as before. Set DISTROZSH_DEFER_PLUGINS=no to always do so.
# ---------------------------------------------------------------------------
_distrozsh_deferred_plugins() {
    local fd="$1"
    zle -F "$fd"
    exec {fd}<&-
    _distrozsh_load_plugins
    if (( $+functions[_zsh_autosuggest_start] )); then
        _zsh_autosuggest_start
    fi
    # Highlight anything typed before the plugins finished loading.
    if (( $+functions[_zsh_highlight] )); then
        _zsh_highlight
    fi
    zle -R
}

() {
    local fd
    if [[ "${DISTROZSH_DEFER_PLUGINS:-yes}" == "yes" && -o interactive && -o zle ]] \
        && exec {fd}</dev/null 2>/dev/null; then
        zle -N _distrozsh_deferred_plugins
        zle -F -w "$fd" _distrozsh_deferred_plugins
    else
        _distrozsh_load_plugins
    fi
}

# ---------------------------------------------------------------------------
# Misc
# ---------------------------------------------------------------------------
# Never let the Python virtualenv indicator override the DistroZSH prompt.
VIRTUAL_ENV_DISABLE_PROMPT=1
