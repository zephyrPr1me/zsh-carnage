# 46-editor.zsh — Neovim / LazyVim helpers.

if (( $+commands[nvim] )); then
  alias nvimconf='nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"'
fi

# lazygit with a friendly hint when missing.
lg() {
  if (( $+commands[lazygit] )); then
    command lazygit "$@"
  else
    print -u2 "lazygit is not installed (run install-tools.sh)"
    return 1
  fi
}

# Open Neovim at the current git/project root.
nroot() {
  emulate -L zsh
  local root
  root=$(command git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  if (( $+commands[nvim] )); then
    command nvim "$root" "$@"
  else
    print -u2 "nvim is not installed (run install-tools.sh)"
    return 1
  fi
}
