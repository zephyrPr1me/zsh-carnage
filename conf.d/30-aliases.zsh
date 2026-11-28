# 30-aliases.zsh — interactive shortcuts. Use \command to bypass an alias.

# ----------------------------------------------------------- navigation ----
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias d='dirs -v'
alias home='cd ~'

# ------------------------------------------------------------- listing ----
if (( $+commands[eza] )); then
  alias ls='eza --icons=auto --group-directories-first --color=auto'
  alias l='eza -l --icons=auto --group-directories-first'
  alias ll='eza -lah --icons=auto --group-directories-first --git --time-style=long-iso'
  alias la='eza -lah --icons=auto --group-directories-first'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
  alias lta='eza --tree --level=3 --icons=auto --group-directories-first -a'
else
  alias ls='ls --color=auto'
  alias l='ls -CF --color=auto'
  alias ll='ls -lah --color=auto'
  alias la='ls -lah --color=auto'
  alias lt='tree -C -L 2'
fi
(( $+commands[tree] )) && alias tree='tree -C'

if [[ -n ${BAT_BIN:-} ]]; then
  alias bat="$BAT_BIN"
  alias catp="$BAT_BIN --style=plain --paging=never"
  alias catn="$BAT_BIN --style=numbers,grid --paging=never"
fi
[[ -n ${FD_BIN:-} ]] && alias fd="$FD_BIN"

alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias rg='rg --smart-case'
alias df='df -hT'
alias free='free -h'
alias du1='du -h --max-depth=1'
alias dus='du -sh * | sort -h'
alias less='less -R'
alias j='jobs -l'
alias h='fc -l -30'

# --------------------------------------------------------------- files ----
alias rm='rm -I --preserve-root'
alias cp='cp -iv'
alias mv='mv -iv'
alias mkdir='mkdir -pv'
alias md='mkdir -p'
alias rd='rmdir'
alias ln='ln -iv'
alias dd='dd status=progress'
alias tarnow='tar -acf'
alias untar='tar -xf'
alias open='xdg-open'

# -------------------------------------------------------------- system ----
alias sudo='sudo '
alias please='sudo '
alias cls='clear'
alias reload='exec zsh -l'
alias zreload='source ~/.zshrc'
alias zshrc='$EDITOR ~/.zshrc'
alias zshconf='$EDITOR $ZSH_CONFIG_DIR'
alias zshdocs='less $ZSH_CONFIG_DIR/README.md'
alias zshdoctor='zsh-doctor'
alias ports='ss -tulpn'
alias netstat='ss -tulpn'
alias ip='ip -c'
alias ipl='ip -c -br a'
alias dfree='df -h'
alias mem='free -h'
alias psg='ps aux | grep -v grep | grep -i --color=auto'

# ------------------------------------------------------------- editors ----
(( $+commands[nvim] )) && { alias vim='nvim'; alias vi='nvim'; }
(( $+commands[emacs] )) && alias em='emacs -nw'
(( $+commands[code-oss] )) && alias code='code-oss'

# ------------------------------------------------------------ download ----
alias wget='wget -c'
