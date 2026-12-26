# =============================================================================
# DistroZSH - layouts/compact.zsh (compact)
# =============================================================================
#
# Compact classic single line with hostname:
#
#   user@host:~/Projects$
#   (venv) user@host:~/Projects (main)$      (with segments)
#
# =============================================================================

# Context segments (see zsh/14-prompt.zsh): ${_distrozsh_seg_*} are expanded
# at render time, DISTROZSH_FMT_* tell the engine how to format them here
# (@@ = the value), and RPROMPT is left empty for the shared right segments.
_distrozsh_prompt() {
    local -r git="${DISTROZSH_THEME_GIT_COLOR:-$DISTROZSH_THEME_DISTRO_COLOR}"
    DISTROZSH_FMT_VENV="(@@) "
    DISTROZSH_FMT_GIT=" %F{$git}(@@)%f"
    PROMPT="\${_distrozsh_seg_venv}%B%(#.%F{${DISTROZSH_THEME_ROOT_COLOR}}.%F{${DISTROZSH_THEME_USER_COLOR}})%n%F{${DISTROZSH_THEME_DISTRO_COLOR}}@%m%f%F{${DISTROZSH_THEME_PATH_COLOR}}:%B%~%b%f\${_distrozsh_seg_git} %B%(#.%F{${DISTROZSH_THEME_ROOT_PROMPT_COLOR}}#.%F{${DISTROZSH_THEME_PROMPT_COLOR}}\$)%b%f "
    RPROMPT=""
}
