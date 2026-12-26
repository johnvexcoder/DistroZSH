# =============================================================================
# DistroZSH - layouts/kali.zsh (classic Kali-style, default)
# =============================================================================
#
# Two-line boxed layout, the DistroZSH identity:
#
#   ┌──(user◉distribution)-[~/Projects]
#   └─$
#
# With context segments (virtualenv, git branch, SSH host):
#
#   ┌──(venv)─(user@host◉distribution)-[~/Projects]-[main]
#   └─$                                          × 1 bg:1
#
# Colors are read from the active theme. Structure never changes per theme.
#
# =============================================================================

# Context segments (see zsh/14-prompt.zsh): ${_distrozsh_seg_*} are expanded
# at render time, DISTROZSH_FMT_* tell the engine how to format them here
# (@@ = the value), and RPROMPT is left empty for the shared right segments.
_distrozsh_prompt() {
    local -r sep="$DISTROZSH_THEME_SEPARATOR_COLOR"
    local -r git="${DISTROZSH_THEME_GIT_COLOR:-$DISTROZSH_THEME_DISTRO_COLOR}"
    DISTROZSH_FMT_VENV="(%f@@%F{$sep})─"
    DISTROZSH_FMT_GIT="-[%B%F{$git}@@%b%F{$sep}]"
    PROMPT="%F{$sep}┌──\${_distrozsh_seg_venv}(%B%(#.%F{${DISTROZSH_THEME_ROOT_COLOR}}.%F{${DISTROZSH_THEME_USER_COLOR}})%n${_DISTROZSH_SSH:+@%m}%f%F{$sep}◉%F{${DISTROZSH_THEME_DISTRO_COLOR}}${DISTROZSH_DISTRO_LABEL}%b%f%F{$sep})-[%B%F{${DISTROZSH_THEME_PATH_COLOR}}%~%b%f%F{$sep}]\${_distrozsh_seg_git}%f"$'\n'"%F{$sep}└─%B%(#.%F{${DISTROZSH_THEME_ROOT_PROMPT_COLOR}}#.%F{${DISTROZSH_THEME_PROMPT_COLOR}}\$)%b%f "
    RPROMPT=""
}
