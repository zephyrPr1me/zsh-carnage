# 45-dev.zsh — python, node, rust, go, ssh, tmux helpers.

# --------------------------------------------------------------- python ----
alias py='python3'
(( $+commands[pip3] )) && alias pip='pip3'
alias pt='python3 -m pytest'
alias pyhttp='python3 -m http.server 8000 --bind 127.0.0.1'

venv() {
  emulate -L zsh
  local dir=${1:-.venv}
  if [[ -f $dir/bin/activate ]]; then
    source "$dir/bin/activate"
  else
    python3 -m venv "$dir" && source "$dir/bin/activate" || {
      print -u2 "failed to create venv (sudo apt install python3-venv)"
      return 1
    }
  fi
  print -r -- "venv: ${VIRTUAL_ENV:-none}"
}

va() {
  emulate -L zsh
  local d=$PWD
  while [[ $d != / ]]; do
    if [[ -f $d/.venv/bin/activate ]]; then source "$d/.venv/bin/activate"; return; fi
    if [[ -f $d/venv/bin/activate  ]]; then source "$d/venv/bin/activate";  return; fi
    d=${d:h}
  done
  print -u2 "no .venv/venv found above $PWD"
  return 1
}

pyclean() {
  emulate -L zsh
  find . -type d \( -name __pycache__ -o -name .pytest_cache -o -name .mypy_cache -o -name .ruff_cache \) \
    -prune -exec /bin/rm -rf {} + 2>/dev/null
  find . -type f \( -name '*.pyc' -o -name '*.pyo' \) -delete 2>/dev/null
  print -r -- "python caches removed"
}

uvvenv() {
  emulate -L zsh
  has uv || { print -u2 "uv is not installed"; return 1; }
  uv venv "${1:-.venv}" && source "${1:-.venv}/bin/activate"
}
alias uvsync='uv sync'
alias uvrun='uv run'
alias uvi='uv pip install'
alias uva='uv add'

# ----------------------------------------------------------------- node ----
alias ni='npm install'
alias nid='npm install --save-dev'
alias nr='npm run'
alias nrd='npm run dev'
alias nrb='npm run build'
alias nrt='npm test'
alias nrs='npm start'
alias pn='pnpm'
alias pnx='pnpm dlx'
alias bun='bun'
alias bunx='bunx'
alias fnmls='fnm list'
alias fnmu='fnm use'

# ----------------------------------------------------------------- rust ----
alias cb='cargo build'
alias cbr='cargo build --release'
alias cr='cargo run'
alias crr='cargo run --release'
alias ct='cargo test'
alias cc='cargo check'
alias ccl='cargo clippy --all-targets -- -D warnings'
alias cfmt='cargo fmt'
alias cdoc='cargo doc --open'

# ------------------------------------------------------------------ go -----
alias gor='go run .'
alias gob='go build ./...'
alias got='go test ./...'
alias goc='go clean -testcache'
alias gov='go vet ./...'

# ----------------------------------------------------------------- ssh -----
sshkey() {
  emulate -L zsh
  local name=${1:-id_ed25519} comment=${2:-$USER@$(hostname)}
  [[ -f $HOME/.ssh/$name ]] && { print -u2 "already exists: ~/.ssh/$name"; return 1; }
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  ssh-keygen -t ed25519 -a 100 -C "$comment" -f "$HOME/.ssh/$name"
}

sshl() {
  emulate -L zsh
  (( $+commands[fzf] )) || { print -u2 "fzf is not installed"; return 1; }
  local conf="$HOME/.ssh/config" host
  [[ -r $conf ]] || { print -u2 "no ~/.ssh/config"; return 1; }
  host=$(awk '/^[[:space:]]*Host[[:space:]]/ && $2 !~ /[*?]/ {print $2}' "$conf" | fzf --prompt 'ssh> ')
  [[ -n $host ]] && ssh "$host"
}

agent-add()  { ssh-add "$@"; }
agent-list() { ssh-add -l; }

# ---------------------------------------------------------------- tmux -----
ta() {
  emulate -L zsh
  local name=${1:-main}
  tmux attach -t "$name" 2>/dev/null || tmux new -s "$name"
}
tl() { tmux ls; }
tn() { tmux new -s "${1:-main}"; }
tk() { tmux kill-session -t "${1:?usage: tk <session>}"; }
alias tmuxls='tmux ls'

# ------------------------------------------------------------- projects ----
mkproj() {
  emulate -L zsh
  local name=$1 type=${2:-python}
  [[ -n $name ]] || { print -u2 "usage: mkproj <name> [python|node|go|rust|web]"; return 1; }
  local dir="$HOME/Projects/$name"
  [[ -e $dir ]] && { print -u2 "already exists: $dir"; return 1; }
  mkdir -p "$dir" && cd "$dir" || return 1
  git init -q
  print -r -- "# $name" > README.md
  case $type in
    python)
      print -r -- '.venv/
__pycache__/
*.py[cod]
.env
' > .gitignore ;;
    node|web)
      print -r -- 'node_modules/
dist/
.env
' > .gitignore ;;
    go)
      print -r -- 'bin/
.env
' > .gitignore
      has go && go mod init "$name" 2>/dev/null ;;
    rust)
      has cargo && cargo init --name "$name" -q 2>/dev/null ;;
    *)
      print -r -- '.env
' > .gitignore ;;
  esac
  git add -A && git commit -qm "init: $name" 2>/dev/null
  print -r -- "created $dir"
}
