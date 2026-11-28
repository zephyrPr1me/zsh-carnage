# 05-options.zsh — shell behaviour.
# Most options are safe to re-apply; disable any in local.zsh with unsetopt.

setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt AUTO_RESUME
setopt LONG_LIST_JOBS

setopt EXTENDED_GLOB
setopt NULL_GLOB
setopt INTERACTIVE_COMMENTS
setopt RC_QUOTES

setopt PROMPT_SUBST
setopt NO_BEEP
setopt NO_FLOW_CONTROL

setopt HASH_CMDS
setopt HASH_DIRS

setopt AUTO_MENU
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
setopt LIST_ROWS_FIRST

# Command autocorrection (not argument correction — that is too aggressive).
setopt CORRECT
unsetopt CORRECT_ALL
