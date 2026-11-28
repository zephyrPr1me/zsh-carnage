# 80-hooks.zsh — automation: auto-ls, auto-venv, title, ssh-agent.

autoload -Uz add-zsh-hook

# ------------------------------------------------------------- auto-ls -----
_zsh_auto_ls() {
  (( ${ZSH_AUTO_LS:-1} )) || return 0
  [[ -o interactive ]] || return 0
  if (( $+commands[eza] )); then
    eza --icons=auto --group-directories-first --color=auto
  else
    command ls --color=auto
  fi
}

# ---------------------------------------------------------- auto-venv ------
_zsh_auto_venv() {
  (( ${ZSH_AUTO_VENV:-1} )) || return 0

  if [[ -n ${VIRTUAL_ENV:-} ]]; then
    case $PWD/ in
      ${VIRTUAL_ENV}/*) return 0 ;;
    esac
    (( $+functions[deactivate] )) && deactivate
  fi

  local d=$PWD depth=0
  while [[ $d != / && $depth -le 3 ]]; do
    if [[ -f $d/.venv/bin/activate ]]; then
      source "$d/.venv/bin/activate"
      return 0
    fi
    if [[ -f $d/venv/bin/activate ]]; then
      source "$d/venv/bin/activate"
      return 0
    fi
    d=${d:h}
    (( depth++ ))
  done
  return 0
}

# ---------------------------------------------------------- title ----------
_zsh_title() {
  (( ${ZSH_AUTO_TITLE:-1} )) || return 0
  [[ -n ${TERM:-} && ${TERM:-} != dumb ]] || return 0
  print -Pn "\e]0;%n@%m: %~\a"
}

# -------------------------------------------------------- ssh-agent --------
_zsh_ssh_agent() {
  (( ${ZSH_AUTO_SSH_AGENT:-1} )) || return 0
  (( $+commands[ssh-agent] )) || return 0

  local rc=0 sock="$HOME/.ssh/agent.sock"

  # Reuse a working forwarded/current agent (rc 1 = agent with no keys).
  if [[ -n ${SSH_AUTH_SOCK:-} ]]; then
    ssh-add -l >/dev/null 2>&1
    rc=$?
    (( rc == 0 || rc == 1 )) && return 0
  fi

  if [[ -S $sock ]]; then
    SSH_AUTH_SOCK=$sock ssh-add -l >/dev/null 2>&1
    rc=$?
    if (( rc == 0 || rc == 1 )); then
      export SSH_AUTH_SOCK=$sock
      return 0
    fi
    command rm -f "$sock"
  fi

  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh" 2>/dev/null
  (umask 077; ssh-agent -a "$sock" >/dev/null 2>&1) || return 0
  export SSH_AUTH_SOCK=$sock
}

# ------------------------------------------------------------- install -----
for _zsh_hook in _zsh_auto_ls _zsh_auto_venv; do
  add-zsh-hook -d chpwd "$_zsh_hook" 2>/dev/null
  add-zsh-hook chpwd "$_zsh_hook"
done
add-zsh-hook -d precmd _zsh_title 2>/dev/null
add-zsh-hook precmd _zsh_title
unset _zsh_hook

_zsh_auto_venv
_zsh_ssh_agent
