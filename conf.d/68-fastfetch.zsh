# 68-fastfetch.zsh — branded system banner on every new terminal.
#
#   ff    full banner
#   ffs   compact banner
#
# Controls (override in local.zsh or env):
#   ZSH_AUTO_FASTFETCH=0      disable automatic banner
#   ZSH_FASTFETCH_LOGIN_ONLY=1  only in login shells
#   ZSH_FASTFETCH_TMUX=0      skip inside tmux
#   ZSH_FASTFETCH_CLEAR=1     clear the screen first

(( ${+ZSH_AUTO_FASTFETCH} )) || ZSH_AUTO_FASTFETCH=1
: ${ZSH_FASTFETCH_LOGIN_ONLY:=0}
: ${ZSH_FASTFETCH_TMUX:=1}
: ${ZSH_FASTFETCH_CLEAR:=0}

typeset -g _ZSH_FF_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/config.jsonc"

ff() {
  if (( $+commands[fastfetch] )); then
    command fastfetch --config "$_ZSH_FF_CONFIG" "$@"
  else
    print -u2 "fastfetch is not installed (run install-tools.sh)"
    return 1
  fi
}

ffs() {
  if (( $+commands[fastfetch] )); then
    command fastfetch --config "$_ZSH_FF_CONFIG" \
      --structure "Title:OS:Shell:CPU:Memory:LocalIP" "$@"
  else
    print -u2 "fastfetch is not installed (run install-tools.sh)"
    return 1
  fi
}

if (( $+commands[fastfetch] )); then
  autoload -Uz add-zsh-hook

  _zsh_fastfetch_boot() {
    (( ${ZSH_AUTO_FASTFETCH:-1} )) || return 0
    [[ -o interactive ]]            || return 0
    [[ -t 1 ]]                      || return 0
    [[ -z ${ZSH_EXECUTION_STRING:-} ]] || return 0
    [[ -z ${ZSH_FASTFETCH_SHOWN:-} ]]  || return 0

    if (( ${ZSH_FASTFETCH_LOGIN_ONLY:-0} )) && [[ ! -o login ]]; then
      return 0
    fi
    if (( ! ${ZSH_FASTFETCH_TMUX:-1} )) && [[ -n ${TMUX:-} ]]; then
      return 0
    fi

    typeset -g ZSH_FASTFETCH_SHOWN=1
    add-zsh-hook -d precmd _zsh_fastfetch_boot 2>/dev/null

    (( ${ZSH_FASTFETCH_CLEAR:-0} )) && clear
    command fastfetch --config "$_ZSH_FF_CONFIG" 2>/dev/null
    return 0
  }

  add-zsh-hook -d precmd _zsh_fastfetch_boot 2>/dev/null
  add-zsh-hook precmd _zsh_fastfetch_boot
fi
