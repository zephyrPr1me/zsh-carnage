# 15-keybindings.zsh — emacs keymap + useful widgets.

bindkey -e

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# terminfo-aware arrows (xterm, tmux, screen, alacritty, kitty ...)
zmodload zsh/terminfo 2>/dev/null
[[ -n ${terminfo[kcuu1]:-} ]] && bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
[[ -n ${terminfo[kcud1]:-} ]] && bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
[[ -n ${terminfo[khome]:-} ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n ${terminfo[kend]:-}  ]] && bindkey "${terminfo[kend]}" end-of-line
[[ -n ${terminfo[kdch1]:-} ]] && bindkey "${terminfo[kdch1]}" delete-char

# Common terminal sequences
bindkey '^[[H'     beginning-of-line
bindkey '^[[F'     end-of-line
bindkey '^[[1~'    beginning-of-line
bindkey '^[[4~'    end-of-line
bindkey '^[[3~'    delete-char
bindkey '^H'       backward-delete-char
bindkey '^?'       backward-delete-char
bindkey '^[[3;5~'  kill-word
bindkey '^[[1;5C'  forward-word
bindkey '^[[1;5D'  backward-word
bindkey '^[[Z'     reverse-menu-complete

# Edit the current command line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Expand the alias under the cursor (Ctrl-X a)
zle -C expand-alias complete-word _expand_alias
bindkey '^Xa' expand-alias
