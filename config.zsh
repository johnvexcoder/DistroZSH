# =============================================================================
# DistroZSH - config.zsh (user configuration)
# =============================================================================
#
# This file is YOURS. It is installed with sane defaults (everything below is
# commented out) and is never overwritten by re-running the installer.
#
# Uncomment the lines you want and restart zsh (or `exec zsh`).
#
# =============================================================================

# ---------------------------------------------------------------------------
# Theme
# ---------------------------------------------------------------------------
#   auto   - detect from the running distribution (default)
#   fedora, ubuntu, mint, debian, kali, arch, manjaro, endeavour, opensuse,
#   pop, elementary, zorin, rocky, almalinux, centos, oracle, artix, parrot,
#   neon, peppermint, generic
#   <anything else> - your own theme from ~/.config/distrozsh/themes/
# ---------------------------------------------------------------------------
# DISTROZSH_THEME=auto

# ---------------------------------------------------------------------------
# Layout
# ---------------------------------------------------------------------------
#   kali     - classic Kali-style two-line box (default)
#   oneline  - classic one-line
#   minimal  - path + prompt symbol only
#   compact  - compact user@host:path
# ---------------------------------------------------------------------------
# DISTROZSH_LAYOUT=kali

# ---------------------------------------------------------------------------
# Behaviour
# ---------------------------------------------------------------------------
# Print a blank line before every prompt (Kali-style breathing room).
# DISTROZSH_NEWLINE_BEFORE_PROMPT=no

# Set the terminal window title to user@host: dir.
# DISTROZSH_SET_TITLE=yes

# Location of the history database.
# DISTROZSH_HISTFILE=~/.zsh_history

# Key that toggles between your layout and oneline (bindkey syntax).
# Default Ctrl+X Ctrl+P; '^P' restores the pre-2.2 binding; none disables it.
# DISTROZSH_TOGGLE_KEY='^X^P'

# Load zsh-autosuggestions and zsh-syntax-highlighting just after the first
# prompt is drawn instead of before it (faster prompt, same result).
# DISTROZSH_DEFER_PLUGINS=yes

# ---------------------------------------------------------------------------
# Context segments (each appears only when it applies)
# ---------------------------------------------------------------------------
#   venv      active Python virtualenv
#   git       current git branch (read from .git/HEAD, no git process)
#   ssh       user@host instead of user when logged in over SSH
#   status    exit code of the last command, when non-zero   (right side)
#   jobs      number of background jobs, when any            (right side)
#   duration  run time of the last command, when slow        (right side)
# DISTROZSH_SEGMENTS="venv git ssh status jobs duration"   # "" disables all

# Mark the git branch with * when there are uncommitted changes. This runs
# `git diff` before every prompt inside every repository you enter (~5 ms),
# so it is off. The call disables the repository-controlled programs a diff
# can trigger (fsmonitor, pager, external diff, textconv) and is skipped in
# repositories whose own config defines filters or includes other files.
# DISTROZSH_GIT_DIRTY=no

# Show a command's duration once it ran for at least this many seconds.
# DISTROZSH_DURATION_MIN=3

# ---------------------------------------------------------------------------
# Command-not-found handling
# ---------------------------------------------------------------------------
#   auto    - distribution handler first, built-in fallback second (default)
#   distro  - only the distribution's own handler (pkgfile, command-not-found, ...)
#   builtin - always the built-in fallback (typo suggestions + package hint)
#   off     - stock zsh behaviour
# DISTROZSH_COMMAND_NOT_FOUND=auto

# Interactive spell correction for mistyped commands (zsh `setopt correct`).
# DISTROZSH_COMMAND_CORRECTION=yes
