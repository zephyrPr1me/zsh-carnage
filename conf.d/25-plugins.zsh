# 25-plugins.zsh — optional integrations; everything degrades gracefully.

# ------------------------------------------------------------------ fzf ----
if (( $+commands[fzf] )); then
  if [[ -n ${FD_BIN:-} ]]; then
    export FZF_DEFAULT_COMMAND="$FD_BIN --type f --hidden --follow --exclude .git 2>/dev/null"
    export FZF_ALT_C_COMMAND="$FD_BIN --type d --hidden --follow --exclude .git 2>/dev/null"
  elif (( $+commands[rg] )); then
    export FZF_DEFAULT_COMMAND="rg --files --hidden --glob '!.git' 2>/dev/null"
    export FZF_ALT_C_COMMAND="rg --files --hidden --glob '!.git' 2>/dev/null | xargs -r dirname | sort -u"
  fi

  export FZF_DEFAULT_OPTS="
    --height=60%
    --layout=reverse
    --border=rounded
    --info=inline-right
    --prompt='❯ '
    --pointer='▶'
    --marker='✓'
    --preview-window=right:60%:wrap
    --color=fg:#c0caf5,bg:#1a1b26,hl:#7aa2f7
    --color=fg+:#c0caf5,bg+:#292e42,hl+:#7dcfff
    --color=info:#7aa2f7,prompt:#7dcfff,pointer:#bb9af7
    --color=marker:#9ece6a,spinner:#bb9af7,header:#565f89,border:#3b4261
  "

  if [[ -n ${BAT_BIN:-} ]]; then
    export FZF_CTRL_T_OPTS="--preview '$BAT_BIN --style=numbers --color=always --line-range=:200 {} 2>/dev/null || cat {}'"
  else
    export FZF_CTRL_T_OPTS="--preview 'cat {}'"
  fi
  if (( $+commands[eza] )); then
    export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {} 2>/dev/null | head -100'"
  fi
  export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window=down:3:wrap"

  # Distro-provided widgets: Ctrl-R history, Ctrl-T files, Alt-C cd, **<Tab>
  # Only when ZLE is active (a real terminal), otherwise the scripts try to
  # toggle the read-only `zle` option and print an error.
  if [[ -t 0 && -t 1 && -o zle ]]; then
    for _fzf_file in \
      /usr/share/doc/fzf/examples/key-bindings.zsh \
      /usr/share/fzf/key-bindings.zsh \
      /usr/share/fzf/shell/key-bindings.zsh \
      "$HOME/.fzf/shell/key-bindings.zsh"
    do
      [[ -r $_fzf_file ]] && { source "$_fzf_file" 2>/dev/null; break; }
    done
    for _fzf_file in \
      /usr/share/doc/fzf/examples/completion.zsh \
      /usr/share/fzf/completion.zsh \
      /usr/share/fzf/shell/completion.zsh \
      "$HOME/.fzf/shell/completion.zsh"
    do
      [[ -r $_fzf_file ]] && { source "$_fzf_file" 2>/dev/null; break; }
    done
    unset _fzf_file
  fi
fi

# ------------------------------------------------------ autosuggestions ----
if (( $+commands[zsh] )); then
  export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#565f89'
  export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
  export ZSH_AUTOSUGGEST_USE_ASYNC=0
  for _as_file in \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
    "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
  do
    [[ -r $_as_file ]] && { source "$_as_file"; break; }
  done
  unset _as_file
  zmodload zsh/zleparameter 2>/dev/null
  if (( $+widgets[autosuggest-accept] )); then
    bindkey '^ ' autosuggest-accept
  fi
fi

# -------------------------------------------------------------- zoxide -----
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# -------------------------------------------------------------- direnv -----
if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

# ----------------------------------------------------------------- fnm -----
if (( $+commands[fnm] )); then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

