# 35-git.zsh — git aliases and helpers.

alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add -A'
alias gap='git add -p'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gcan='git commit --amend --no-edit'
alias gd='git diff'
alias gds='git diff --staged'
alias gdw='git diff --word-diff'
alias gl='git log --oneline --graph --decorate -n 25'
alias glo='git log --oneline --decorate -n 40'
alias glast='git log -1 --stat'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpl='git pull --rebase --autostash'
alias gf='git fetch --all --prune'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gb='git branch -vv'
alias gba='git branch -a'
alias gr='git remote -v'
alias grh='git reset --hard'
alias grs='git restore'
alias gst='git stash'
alias gstp='git stash pop'
alias gclean='git clean -fd'
alias gignore='git status --ignored -s'
alias gwho='git shortlog -sne'
alias gwip='git add -A && git commit -m "WIP"'
alias gunwip='git log -1 --format=%s | grep -q WIP && git reset HEAD~1'

groot() {
  emulate -L zsh
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || {
    print -u2 "not inside a git repository"
    return 1
  }
  cd "$root"
}

gclone() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: gclone <url> [dir]"; return 1; }
  local url=$1 dir=${2:-${${1:t}%.git}}
  git clone "$url" "$dir" && cd "$dir"
}

gnew() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: gnew <dir>"; return 1; }
  local dir=$1
  mkdir -p "$dir" && cd "$dir" || return 1
  git init -q
  print -r -- "# ${dir:t}" > README.md
  print -r -- '.env
' > .gitignore
  git add -A && git commit -qm "init" 2>/dev/null
  print -r -- "initialised ${PWD}"
}

gundo() {
  emulate -L zsh
  git reset --soft HEAD~1
}

gsync() {
  emulate -L zsh
  git pull --rebase --autostash && git push
}

gbclean() {
  emulate -L zsh
  local base
  base=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')
  [[ -z $base ]] && base=main
  git branch --merged "$base" \
    | grep -vE "^\*|^\+|^[[:space:]]*${base}$" \
    | xargs -r git branch -d
}

gpr() {
  emulate -L zsh
  if (( $+commands[gh] )); then
    gh pr create --fill "$@"
  else
    print -u2 "gh is not installed: sudo apt install gh"
    return 1
  fi
}

gsearch() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: gsearch <string>"; return 1; }
  git log --oneline -S "$1" --all
}

fbr() {
  emulate -L zsh
  (( $+commands[fzf] )) || { print -u2 "fzf is not installed"; return 1; }
  local branch
  branch=$(git branch -a --format='%(refname:short)' 2>/dev/null \
    | grep -v '^origin/HEAD' \
    | fzf --prompt 'branch> ')
  [[ -n $branch ]] || return 1
  git checkout "${branch#origin/}"
}
