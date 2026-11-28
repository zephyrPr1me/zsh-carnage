# 95-syntax.zsh — syntax highlighting, sourced after everything else.

for _zsh_hl in \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
do
  [[ -r $_zsh_hl ]] && { source "$_zsh_hl"; break; }
done
unset _zsh_hl

# Styles are applied after loading the plugin; 99-local.zsh can override them.
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor)
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES=(
  default                       'fg=#c0caf5'
  unknown-token                 'fg=#f7768e,bold'
  reserved-word                 'fg=#bb9af7,bold'
  command                       'fg=#9ece6a,bold'
  builtin                       'fg=#9ece6a'
  function                      'fg=#7aa2f7'
  alias                         'fg=#7dcfff'
  precommand                    'fg=#7dcfff'
  commandseparator              'fg=#89ddff'
  path                          'fg=#e0af68'
  pathseparator                 'fg=#89ddff'
  globbing                      'fg=#e0af68'
  single-quoted-argument        'fg=#9ece6a'
  double-quoted-argument        'fg=#9ece6a'
  dollar-quoted-argument        'fg=#9ece6a'
  back-quoted-argument          'fg=#9ece6a'
  comment                       'fg=#565f89,italic'
  redirection                   'fg=#89ddff'
  assign                        'fg=#c0caf5'
  single-hyphen-option          'fg=#e0af68'
  double-hyphen-option          'fg=#e0af68'
  history-expansion             'fg=#bb9af7'
  bracket-error                 'fg=#f7768e,bold'
  bracket-level-1               'fg=#7aa2f7'
  bracket-level-2               'fg=#9ece6a'
  bracket-level-3               'fg=#e0af68'
  cursor                        'bg=#7aa2f7,fg=#1a1b26'
)
