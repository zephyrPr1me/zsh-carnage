# 70-prompt.zsh — custom two-line prompt (no starship).
#
#   (OS-logo)[user]-[host]-[local-ip]-[path]
#   |-❯
#
# Right side: git branch, venv, duration, exit status, jobs, time.
# Configure with: zprompt

zmodload zsh/datetime 2>/dev/null
autoload -Uz add-zsh-hook vcs_info

typeset -g ZSH_PROMPT_CONF="$ZSH_CONFIG_DIR/prompt.conf"
[[ -r $ZSH_PROMPT_CONF ]] && source "$ZSH_PROMPT_CONF"

: ${ZSH_PROMPT_STYLE:=auto}          # auto|nerd|emoji|ascii
: ${ZSH_PROMPT_IP:=1}                # show local ip
: ${ZSH_PROMPT_IP_MODE:=route}       # route|lan|vpn
: ${ZSH_PROMPT_IP_TTL:=30}           # seconds
: ${ZSH_PROMPT_GIT:=1}
: ${ZSH_PROMPT_GIT_DIRTY:=1}
: ${ZSH_PROMPT_VENV:=1}
: ${ZSH_PROMPT_DURATION:=1}
: ${ZSH_PROMPT_STATUS:=1}
: ${ZSH_PROMPT_JOBS:=1}
: ${ZSH_PROMPT_TIME:=0}

# ------------------------------------------------------------ OS / logo ----
typeset -g _zsh_os_id='' _zsh_os_label='Linux'
typeset -g _zsh_logo_nerd=$'\uf17c' _zsh_logo_emoji='🐧'
typeset -g _zsh_prompt_detected_style=emoji

_zsh_prompt_detect_os() {
  emulate -L zsh
  local line id='' name='Linux'
  if [[ -r /etc/os-release ]]; then
    while IFS= read -r line; do
      case $line in
        ID=*)   id=${line#ID=};     id=${id//\"/} ;;
        NAME=*) name=${line#NAME=}; name=${name//\"/} ;;
      esac
    done < /etc/os-release
  fi
  _zsh_os_id=$id
  _zsh_os_label=${name%% *}

  case $id in
    parrot)
      _zsh_os_label='Parrot'; _zsh_logo_nerd=$'\uf17c'; _zsh_logo_emoji='🦜' ;;
    kali)
      _zsh_os_label='Kali';   _zsh_logo_nerd=$'\uf17c'; _zsh_logo_emoji='🐉' ;;
    ubuntu)
      _zsh_os_label='Ubuntu'; _zsh_logo_nerd=$'\uf31b'; _zsh_logo_emoji='🟠' ;;
    debian)
      _zsh_os_label='Debian'; _zsh_logo_nerd=$'\uf306'; _zsh_logo_emoji='🌀' ;;
    fedora)
      _zsh_os_label='Fedora'; _zsh_logo_nerd=$'\uf30a'; _zsh_logo_emoji='🎩' ;;
    centos)
      _zsh_os_label='CentOS'; _zsh_logo_nerd=$'\uf304'; _zsh_logo_emoji='🐧' ;;
    arch|manjaro|endeavouros)
      _zsh_os_label='Arch';   _zsh_logo_nerd=$'\uf17c'; _zsh_logo_emoji='🐧' ;;
    raspbian)
      _zsh_os_label='Raspbian'; _zsh_logo_nerd=$'\uf315'; _zsh_logo_emoji='🍓' ;;
    freebsd)
      _zsh_os_label='FreeBSD'; _zsh_logo_nerd=$'\uf30b'; _zsh_logo_emoji='😈' ;;
    darwin|macos)
      _zsh_os_label='macOS'; _zsh_logo_nerd=$'\uf179'; _zsh_logo_emoji='🍎' ;;
    msys|cygwin|windows)
      _zsh_os_label='Windows'; _zsh_logo_nerd=$'\uf17a'; _zsh_logo_emoji='🪟' ;;
    *)
      _zsh_os_label=${name%% *}; _zsh_logo_nerd=$'\uf17c'; _zsh_logo_emoji='🐧' ;;
  esac
}
_zsh_prompt_detect_os

_zsh_prompt_detect_style() {
  emulate -L zsh
  local cache="$XDG_CACHE_HOME/zsh/prompt-style" style
  if [[ -r $cache ]]; then
    style=$(<"$cache")
  else
    local lang=${(L)${LANG:-${LC_ALL:-${LC_CTYPE:-}}}}
    if [[ $lang == *utf-8* || $lang == *utf8* ]]; then
      if (( $+commands[fc-list] )) && fc-list 2>/dev/null | grep -qi 'nerd font'; then
        style=nerd
      else
        style=emoji
      fi
    else
      style=ascii
    fi
    mkdir -p "${cache:h}" 2>/dev/null
    print -r -- "$style" >| "$cache" 2>/dev/null
  fi
  _zsh_prompt_detected_style=$style
}
_zsh_prompt_detect_style

_zsh_prompt_style() {
  local style=$ZSH_PROMPT_STYLE
  [[ $style == auto ]] && style=$_zsh_prompt_detected_style
  print -rn -- "$style"
}

_zsh_prompt_logo() {
  case $(_zsh_prompt_style) in
    nerd)  print -rn -- "$_zsh_logo_nerd" ;;
    ascii) print -rn -- "$_zsh_os_label" ;;
    *)     print -rn -- "$_zsh_logo_emoji" ;;
  esac
}

_zsh_prompt_char() {
  case $(_zsh_prompt_style) in
    ascii) print -rn -- '>' ;;
    *)     print -rn -- '❯' ;;
  esac
}

# ---------------------------------------------------------------- local ip --
typeset -g _zsh_ip_cache='' _zsh_ip_ts=0

_zsh_local_ip() {
  emulate -L zsh
  local now=${EPOCHSECONDS:-0} ttl=${ZSH_PROMPT_IP_TTL:-30}
  if [[ -n $_zsh_ip_cache ]] && (( now - _zsh_ip_ts < ttl )); then
    print -rn -- "$_zsh_ip_cache"
    return
  fi

  local ip=''
  case ${ZSH_PROMPT_IP_MODE:-route} in
    route)
      ip=$(command ip -4 route get 1.1.1.1 2>/dev/null \
        | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}') ;;
    lan)
      ip=$(command ip -4 -o addr show scope global 2>/dev/null \
        | awk '$2 !~ /^(tun|tap|wg|ppp)/ {print $4; exit}' | cut -d/ -f1) ;;
    vpn)
      ip=$(command ip -4 -o addr show 2>/dev/null \
        | awk '$2 ~ /^(tun|tap|wg|ppp)/ {print $4; exit}' | cut -d/ -f1) ;;
  esac

  [[ -z $ip ]] && ip=$(command ip -4 -o addr show scope global 2>/dev/null \
    | awk '{print $4; exit}' | cut -d/ -f1)
  [[ -z $ip ]] && ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  [[ -z $ip ]] && ip='127.0.0.1'

  _zsh_ip_cache=$ip
  _zsh_ip_ts=$now
  print -rn -- "$ip"
}

refresh-ip() {
  _zsh_ip_cache=''
  _zsh_ip_ts=0
  if [[ -n ${WIDGET:-} ]]; then
    zle reset-prompt
  fi
}

alias refreship='refresh-ip'

# ------------------------------------------------------------------- vcs ----
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:*' max-exports 2
zstyle ':vcs_info:git:*' get-revision false
zstyle ':vcs_info:git:*' use-quilt false
zstyle ':vcs_info:git:*' stagedstr   '%F{114}+%f'
zstyle ':vcs_info:git:*' unstagedstr '%F{196}*%f'
zstyle ':vcs_info:git:*' formats '%F{240}[%f%F{141}%b%f%F{240}]%f%u%c'
zstyle ':vcs_info:git:*' actionformats '%F{240}[%f%F{141}%b%f%F{240}|%f%F{196}%a%f%F{240}]%f%u%c'
if (( ${ZSH_PROMPT_GIT_DIRTY:-1} )); then
  zstyle ':vcs_info:git:*' check-for-changes true
else
  zstyle ':vcs_info:git:*' check-for-changes false
fi

# --------------------------------------------------------------- precmd -----
typeset -g _zsh_cmd_start=''

_zsh_prompt_preexec() {
  _zsh_cmd_start=${EPOCHREALTIME:-0}
}

_zsh_prompt_precmd() {
  local ret=$?
  local dur=''

  if [[ -n $_zsh_cmd_start ]]; then
    local elapsed
    elapsed=$(( (${EPOCHREALTIME:-0} - _zsh_cmd_start) * 1000 ))
    elapsed=${elapsed%.*}
    (( elapsed < 0 )) && elapsed=0
    _zsh_cmd_start=''
    if (( elapsed >= 100 )); then
      if (( elapsed >= 1000 )); then
        dur=$(printf '%d.%01ds' $(( elapsed / 1000 )) $(( (elapsed % 1000) / 100 )))
      else
        dur="${elapsed}ms"
      fi
    fi
  fi

  local user_color='%F{114}' char_color='%F{114}'
  (( EUID == 0 )) && { user_color='%F{196}'; char_color='%F{196}'; }
  (( ret != 0 )) && char_color='%F{196}'

  local logo=$(_zsh_prompt_logo)
  local char=$(_zsh_prompt_char)
  local ip='' ip_seg=''
  if (( ${ZSH_PROMPT_IP:-1} )); then
    ip=$(_zsh_local_ip)
    [[ -n $ip ]] && ip_seg="%F{240}-[%f%F{141}${ip}%f%F{240}]%f"
  fi

  PROMPT="%F{240}(%f%F{208}${logo}%f%F{240})%f%F{240}[%f${user_color}%n%f%F{240}]-[%f%F{81}%m%f%F{240}]${ip_seg}-[%f%F{75}%~%f%F{240}]%f
%F{240}|-%f ${char_color}${char}%f "

  local -a right
  if (( ${ZSH_PROMPT_GIT:-1} )); then
    vcs_info
    [[ -n ${vcs_info_msg_0_} ]] && right+=("${vcs_info_msg_0_}")
  fi

  if (( ${ZSH_PROMPT_VENV:-1} )); then
    local envname=''
    [[ -n ${VIRTUAL_ENV:-} ]] && envname=${VIRTUAL_ENV:t}
    [[ -z $envname && -n ${CONDA_DEFAULT_ENV:-} ]] && envname=$CONDA_DEFAULT_ENV
    [[ -n $envname ]] && right+=("%F{240}[%f%F{114}${envname}%f%F{240}]%f")
  fi

  if (( ${ZSH_PROMPT_DURATION:-1} )) && [[ -n $dur ]]; then
    right+=("%F{240}[%f%F{244}${dur}%f%F{240}]%f")
  fi
  if (( ${ZSH_PROMPT_STATUS:-1} )) && (( ret != 0 )); then
    right+=("%F{240}[%f%F{196}${ret}%f%F{240}]%f")
  fi
  if (( ${ZSH_PROMPT_JOBS:-1} )) && (( ${#jobstates} > 0 )); then
    right+=("%F{240}[%f%F{214}%j%f%F{240}]%f")
  fi
  if (( ${ZSH_PROMPT_TIME:-0} )); then
    right+=("%F{240}[%f%F{244}%D{%H:%M:%S}%f%F{240}]%f")
  fi
  RPROMPT="${(j: :)right}"
}

add-zsh-hook -d precmd _zsh_prompt_precmd 2>/dev/null
add-zsh-hook -d preexec _zsh_prompt_preexec 2>/dev/null
add-zsh-hook precmd _zsh_prompt_precmd
add-zsh-hook preexec _zsh_prompt_preexec

PROMPT2='%F{240}|-%f %F{244}...%f '
SPROMPT='zsh: correct %F{196}%R%f to %F{114}%r%f? [nyae] '
PROMPT_EOL_MARK=''

# ------------------------------------------------------------- zprompt ------
_zsh_prompt_conf_set() {
  emulate -L zsh
  local key=$1 val=$2 conf=$ZSH_PROMPT_CONF
  mkdir -p "${conf:h}" 2>/dev/null
  [[ -f $conf ]] || : > "$conf"
  if grep -qE "^${key}=" "$conf" 2>/dev/null; then
    sed -i "s|^${key}=.*|${key}=${val}|" "$conf"
  else
    print -r -- "${key}=${val}" >> "$conf"
  fi
  typeset -g "${key}=${val}"
}

zprompt() {
  emulate -L zsh
  local cmd=${1:-show} key val

  case $cmd in
    style)
      case $2 in
        nerd|emoji|ascii) _zsh_prompt_conf_set ZSH_PROMPT_STYLE "$2" ;;
        auto)
          _zsh_prompt_detect_style
          _zsh_prompt_conf_set ZSH_PROMPT_STYLE auto ;;
        *) print -u2 "usage: zprompt style <auto|nerd|emoji|ascii>"; return 1 ;;
      esac ;;
    git|venv|duration|status|jobs|time|ip)
      key="ZSH_PROMPT_${(U)cmd}"
      case $2 in
        on|1|yes)  val=1 ;;
        off|0|no)  val=0 ;;
        *) print -u2 "usage: zprompt $cmd <on|off>"; return 1 ;;
      esac
      _zsh_prompt_conf_set "$key" "$val" ;;
    ipmode)
      case $2 in
        route|lan|vpn) _zsh_prompt_conf_set ZSH_PROMPT_IP_MODE "$2" ;;
        *) print -u2 "usage: zprompt ipmode <route|lan|vpn>"; return 1 ;;
      esac ;;
    dirty)
      case $2 in
        on|1|yes)  val=1 ;;
        off|0|no)  val=0 ;;
        *) print -u2 "usage: zprompt dirty <on|off>"; return 1 ;;
      esac
      _zsh_prompt_conf_set ZSH_PROMPT_GIT_DIRTY "$val"
      if (( val )); then
        zstyle ':vcs_info:git:*' check-for-changes true
      else
        zstyle ':vcs_info:git:*' check-for-changes false
      fi ;;
    refresh)
      refresh-ip ;;
    edit)
      "${EDITOR:-vim}" "$ZSH_PROMPT_CONF" ;;
    show|'')
      print -r -- "config:   $ZSH_PROMPT_CONF"
      print -r -- "style:    $ZSH_PROMPT_STYLE (detected: $_zsh_prompt_detected_style)"
      print -r -- "ip:       $ZSH_PROMPT_IP (mode: $ZSH_PROMPT_IP_MODE, ttl: ${ZSH_PROMPT_IP_TTL}s)"
      print -r -- "git:      $ZSH_PROMPT_GIT (dirty: $ZSH_PROMPT_GIT_DIRTY)"
      print -r -- "venv:     $ZSH_PROMPT_VENV"
      print -r -- "duration: $ZSH_PROMPT_DURATION"
      print -r -- "status:   $ZSH_PROMPT_STATUS"
      print -r -- "jobs:     $ZSH_PROMPT_JOBS"
      print -r -- "time:     $ZSH_PROMPT_TIME" ;;
    *)
      print -u2 "usage: zprompt [show|style|ip|ipmode|git|dirty|venv|duration|status|jobs|time|refresh|edit]"
      return 1 ;;
  esac

  if [[ -n ${WIDGET:-} ]]; then
    zle reset-prompt
  fi
}

# Render once during startup so the very first prompt is already ours
# (otherwise /etc/zsh/zshrc's default `%m%#` flashes before precmd runs).
_zsh_prompt_precmd
