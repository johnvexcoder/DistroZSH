# =============================================================================
# DistroZSH - 21-history.zsh (history)
# =============================================================================

HISTFILE="${DISTROZSH_HISTFILE:-$HOME/.zsh_history}"
# HISTSIZE (in memory) must be larger than SAVEHIST (on disk): that headroom
# is what lets hist_expire_dups_first drop duplicates before unique commands
# when the file is trimmed. Memory cost is negligible (a few MB at most).
HISTSIZE=50000
SAVEHIST=20000

setopt extended_history       # record timestamp and duration of each command
setopt hist_expire_dups_first # delete duplicates first when HISTFILE size exceeds HISTSIZE
setopt hist_ignore_dups       # ignore duplicated commands history list
setopt hist_ignore_space      # ignore commands that start with space
setopt hist_reduce_blanks     # strip superfluous blanks before saving
setopt hist_verify            # show command with history expansion to user before running it
setopt share_history          # append each command immediately and import new entries

# Note on share_history: commands are written to HISTFILE as soon as they are
# run, so `exec zsh` and parallel terminals no longer lose the most recent
# history (without it, history is only flushed on a clean shell exit, which
# exec never triggers).

# force zsh to show the complete history
alias history="history 0"
