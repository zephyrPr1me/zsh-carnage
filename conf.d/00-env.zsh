# 00-env.zsh — environment, PATH, XDG, editor/pager defaults.
# Safe to source from ~/.zprofile too (guarded).

[[ -n ${_ZSH_ENV_LOADED:-} ]] && return
typeset -g _ZSH_ENV_LOADED=1

export ZSH_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# ---------------------------------------------------------------- PATH -----
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/bin"
  "$HOME/.cargo/bin"
  "$HOME/go/bin"
  "$HOME/.config/emacs/bin"
  "$HOME/.local/share/fnm/aliases/default/bin"
  /usr/local/sbin
  /usr/sbin
  /sbin
  $path
)
export PATH

# ------------------------------------------------------------ editor ------
if (( $+commands[nvim] )); then
  export EDITOR=nvim VISUAL=nvim
else
  export EDITOR=vim VISUAL=vim
fi
export SUDO_EDITOR="$EDITOR"

# ------------------------------------------------------------- pager ------
export PAGER=less
export LESS='-R -F -X -i -M'
export LESSHISTFILE=-
export WORDCHARS='*?_-.[]~=/&;!#$%^(){}<>'

# bat is called batcat on Debian/Parrot
if (( $+commands[bat] )); then
  export BAT_BIN=bat
elif (( $+commands[batcat] )); then
  export BAT_BIN=batcat
fi
if [[ -n ${BAT_BIN:-} ]]; then
  export BAT_STYLE="${BAT_STYLE:-numbers,grid,header}"
  export BAT_PAGER="${BAT_PAGER:-less -R}"
  if (( $+commands[col] )); then
    export MANPAGER="sh -c 'col -bx | $BAT_BIN -l man -p'"
    export MANROFFOPT='-c'
  fi
fi

# fd is called fdfind on Debian/Parrot
if (( $+commands[fd] )); then
  export FD_BIN=fd
elif (( $+commands[fdfind] )); then
  export FD_BIN=fdfind
fi

# git-delta as git pager when available
if (( $+commands[delta] )); then
  export GIT_PAGER=delta
fi

# ------------------------------------------------------------ colors ------
if (( $+commands[dircolors] )); then
  eval "$(dircolors -b)"
fi
# Set lesspipe's LESSOPEN/LESSCLOSE directly instead of eval'ing the
# script (~13 ms saved); paths come from the resolved command.
if (( $+commands[lesspipe] )); then
  export LESSOPEN="| ${commands[lesspipe]} %s"
  export LESSCLOSE="${commands[lesspipe]} %s %s"
fi

# ------------------------------------------------------------- misc -------
if [[ -t 0 ]]; then
  export GPG_TTY="${GPG_TTY:-$(tty 2>/dev/null)}"
fi
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1
export NPM_CONFIG_UPDATE_NOTIFIER=false
export PYTHONUNBUFFERED=1

if (( $+commands[go] )) && [[ -z ${GOPATH:-} ]]; then
  export GOPATH="$HOME/go"
fi

# ------------------------------------------------- automation defaults ----
# Override any of these in ~/.config/zsh/local.zsh
: ${ZSH_AUTO_LS:=1}             # ls after cd
: ${ZSH_AUTO_VENV:=1}           # auto-activate .venv/venv
: ${ZSH_AUTO_TITLE:=1}          # set terminal title
: ${ZSH_AUTO_SSH_AGENT:=1}      # reuse a single ssh-agent
: ${ZSH_AUTO_LS_DEPTH:=0}       # reserved
: ${ZSH_SCAN_SUDO:=0}           # set 1 to let `scan` use sudo
