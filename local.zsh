# ~/.config/zsh/local.zsh — personal overrides, sourced last.
# Uncomment / edit freely; this file is yours.

# --- automation -------------------------------------------------------------
# ZSH_AUTO_LS=0            # do not list files after cd
# ZSH_AUTO_VENV=0          # do not auto-activate .venv/venv
# ZSH_AUTO_TITLE=0         # do not change terminal title
# ZSH_AUTO_SSH_AGENT=0     # do not start/reuse ssh-agent

# --- fastfetch --------------------------------------------------------------
# ZSH_AUTO_FASTFETCH=0     # no banner on new terminals
# ZSH_FASTFETCH_LOGIN_ONLY=1
# ZSH_FASTFETCH_TMUX=0     # skip inside tmux
# ZSH_FASTFETCH_CLEAR=1

# --- prompt -----------------------------------------------------------------
# ZSH_PROMPT_STYLE=nerd    # auto|nerd|emoji|ascii
# ZSH_PROMPT_IP=0
# ZSH_PROMPT_IP_MODE=lan   # route|lan|vpn
# ZSH_PROMPT_IP_TTL=60
# ZSH_PROMPT_GIT=0
# ZSH_PROMPT_GIT_DIRTY=0   # faster in huge repos
# ZSH_PROMPT_VENV=0
# ZSH_PROMPT_DURATION=0
# ZSH_PROMPT_STATUS=0
# ZSH_PROMPT_JOBS=0
# ZSH_PROMPT_TIME=1

# --- scan -------------------------------------------------------------------
# ZSH_SCAN_SUDO=1          # let `scan` run nmap through sudo

# --- extra aliases ----------------------------------------------------------
alias ll='eza -lah --git --icons=auto'
alias vpn='sudo openvpn --config ~/vpn/lab.ovpn'
alias killport='fuser -k'
alias rb='sudo systemctl reboot'      # перезагрузка
alias off='sudo systemctl poweroff'   # выключение
alias zz='systemctl suspend'          # сон
alias lock='loginctl lock-session'    # заблокировать сессию
alias lzz='loginctl lock-session && systemctl suspend'  # блок + сон
alias wget='wget -c '
alias up='sudo apt update && sudo apt upgrade'
alias psmem='ps auxf | sort -nr -k 4'
alias psmem10='ps auxf | sort -nr -k 4 | head -10'
