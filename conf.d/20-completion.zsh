# 20-completion.zsh — compinit, caching, fuzzy matching, colors.

fpath=(
  "$ZSH_CONFIG_DIR/completions"
  /usr/share/zsh-completions
  /usr/local/share/zsh-completions
  $fpath
)
typeset -U fpath

mkdir -p "$XDG_CACHE_HOME/zsh"
_zsh_zdump="$XDG_CACHE_HOME/zsh/zcompdump-${ZSH_VERSION}"

autoload -Uz compinit
if [[ -f $_zsh_zdump && $_zsh_zdump -nt $ZSH_CONFIG_DIR/conf.d/20-completion.zsh ]]; then
  compinit -C -d "$_zsh_zdump"
else
  compinit -d "$_zsh_zdump"
fi
unset _zsh_zdump

zstyle ':completion:*' menu select
zstyle ':completion:*' select-prompt '%F{244}scroll: %p%f'
zstyle ':completion:*' matcher-list \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|=*' \
  'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{244}%d%f'
zstyle ':completion:*:messages'     format '%F{214}%d%f'
zstyle ':completion:*:warnings'     format '%F{196}no matches for: %d%f'
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' complete-options true
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/compcache"
zstyle ':completion:*' rehash true
zstyle ':completion:*' accept-exact-dirs true

# cd: do not suggest ../foo when completing a plain name
zstyle ':completion:*:cd:*' ignore-parent-dirs true

# sudo completion sees sbin paths
zstyle ':completion:*:sudo:*' command-path \
  /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin

# kill completion
zstyle ':completion:*:*:kill:*:processes' command 'ps -eo pid,ppid,user,stat,comm'
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:*:kill:*' force-list always
zstyle ':completion:*:processes-names' command 'ps -eo comm= | sort -u'

# docker: keep completions fast and readable
zstyle ':completion:*:*:docker:*' option-stacking yes
zstyle ':completion:*:*:docker-compose:*' option-stacking yes
