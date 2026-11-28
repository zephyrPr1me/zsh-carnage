# 40-functions.zsh — core helpers: files, search, system, encoding.

zmodload zsh/datetime 2>/dev/null

has() { (( $+commands[$1] )) }

# ------------------------------------------------------------ directory ----
mkcd() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: mkcd <dir>"; return 1; }
  mkdir -p -- "$1" && cd -- "$1"
}
take() { mkcd "$@" }

up() {
  emulate -L zsh
  local n=${1:-1} p=''
  [[ $n == <-> ]] || { print -u2 "usage: up [count]"; return 1; }
  repeat $n p+='../'
  cd -- "$p"
}

# -------------------------------------------------------------- archives ---
extract() {
  emulate -L zsh
  [[ -f $1 ]] || { print -u2 "usage: extract <archive>"; return 1; }
  local f=$1
  case $f in
    *.tar.gz|*.tgz)   tar xzf "$f" ;;
    *.tar.bz2|*.tbz2) tar xjf "$f" ;;
    *.tar.xz|*.txz)   tar xJf "$f" ;;
    *.tar.zst|*.tzst) tar --zstd -xf "$f" ;;
    *.tar)            tar xf "$f" ;;
    *.zip)            unzip "$f" ;;
    *.7z)             7z x "$f" ;;
    *.rar)
      if has unrar; then unrar x "$f"; else 7z x "$f"; fi ;;
    *.gz)             gunzip -k "$f" ;;
    *.bz2)            bunzip2 -k "$f" ;;
    *.xz)             unxz -k "$f" ;;
    *.zst)            zstd -d "$f" ;;
    *.deb)            dpkg-deb -x "$f" "${f%.deb}" ;;
    *.rpm)
      if has rpm2cpio && has cpio; then
        rpm2cpio "$f" | cpio -idmv
      else
        print -u2 "rpm2cpio/cpio not installed"
        return 1
      fi ;;
    *)
      print -u2 "unknown archive type: $f"
      return 1 ;;
  esac
}

mkarchive() {
  emulate -L zsh
  local name=${1:-archive-$(date +%Y%m%d-%H%M%S).tar.gz}
  shift
  (( $# )) || { print -u2 "usage: mkarchive <name.tar.gz> <files...>"; return 1; }
  tar -czf "$name" -- "$@" && print -r -- "created $name"
}

backup() {
  emulate -L zsh
  local src=${1:-.}
  local abs=${src:A}
  local dest="$HOME/backups"
  mkdir -p "$dest"
  local out="$dest/${abs:t}-$(date +%Y%m%d-%H%M%S).tar.gz"
  tar -czf "$out" -C "${abs:h}" "${abs:t}" && print -r -- "backup: $out"
}

# ----------------------------------------------------------------- fzf -----
fcd() {
  emulate -L zsh
  (( $+commands[fzf] )) || { print -u2 "fzf is not installed"; return 1; }
  local dir
  if [[ -n ${FD_BIN:-} ]]; then
    dir=$("$FD_BIN" --type d --hidden --follow --exclude .git --max-depth 6 . "${1:-$HOME}" 2>/dev/null \
      | fzf --prompt 'cd> ' --preview 'eza --tree --level=1 --color=always {} 2>/dev/null | head -60')
  else
    dir=$(find "${1:-$HOME}" -maxdepth 5 -type d 2>/dev/null \
      | fzf --prompt 'cd> ')
  fi
  [[ -n $dir ]] && cd -- "$dir"
}

fkill() {
  emulate -L zsh
  (( $+commands[fzf] )) || { print -u2 "fzf is not installed"; return 1; }
  local sig=${1:-TERM} pid
  pid=$(ps -eo pid,user,pcpu,pmem,comm,args --sort=-pcpu \
    | fzf --header-lines=1 --prompt 'kill> ' | awk '{print $1}')
  [[ -n $pid ]] && kill -"$sig" "$pid" && print -r -- "sent SIG$sig to $pid"
}

fopen() {
  emulate -L zsh
  (( $+commands[fzf] )) || { print -u2 "fzf is not installed"; return 1; }
  local file
  if [[ -n ${FD_BIN:-} ]]; then
    file=$("$FD_BIN" --type f --hidden --exclude .git . "${1:-.}" 2>/dev/null | fzf --prompt 'open> ')
  else
    file=$(find "${1:-.}" -type f 2>/dev/null | fzf --prompt 'open> ')
  fi
  [[ -n $file ]] && xdg-open "$file" >/dev/null 2>&1 &
}

# -------------------------------------------------------------- serving ----
serve() {
  emulate -L zsh
  local port=8000 host=127.0.0.1
  while (( $# )); do
    case $1 in
      -a|--all) host=0.0.0.0 ;;
      -p|--port) shift; port=$1 ;;
      <->) port=$1 ;;
      *) print -u2 "usage: serve [port] [-a|--all]"; return 1 ;;
    esac
    shift
  done
  [[ $port == <-> ]] || { print -u2 "invalid port: $port"; return 1; }
  print -r -- "serving $PWD on http://$host:$port/"
  python3 -m http.server "$port" --bind "$host"
}

# --------------------------------------------------------------- system ----
sysinfo() {
  emulate -L zsh
  print -r -- "OS:       $(. /etc/os-release 2>/dev/null; print -r -- "${PRETTY_NAME:-unknown}")"
  print -r -- "Kernel:   $(uname -srm)"
  print -r -- "Host:     $(hostname)"
  print -r -- "User:     $USER"
  print -r -- "Uptime:   $(uptime -p 2>/dev/null || uptime)"
  print -r -- "Shell:    zsh $ZSH_VERSION"
  print -r -- "Terminal: ${TERM:-unknown}"
  print -r -- "CPU:      $(nproc) threads"
  print -r -- "Memory:   $(free -h | awk '/^Mem:/ {print $3 " / " $2}')"
  print -r -- "Disk /:   $(df -h / | awk 'NR==2 {print $3 " / " $2 " (" $5 ")"}')"
}

netinfo() {
  emulate -L zsh
  print -r -- "== interfaces =="
  command ip -c -br a
  print -r -- $'\n== routes =='
  command ip route
  print -r -- $'\n== dns =='
  grep -E '^nameserver' /etc/resolv.conf 2>/dev/null
}

localip() {
  emulate -L zsh
  local ip
  ip=$(command ip -4 -o addr show scope global 2>/dev/null \
    | awk '{print $4}' | cut -d/ -f1 | head -n1)
  [[ -z $ip ]] && ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  print -r -- "${ip:-127.0.0.1}"
}

vpnip() {
  emulate -L zsh
  command ip -4 -o addr show 2>/dev/null \
    | awk '$2 ~ /^(tun|tap|wg|ppp)/ {print $4}' \
    | cut -d/ -f1 | head -n1
}

pubip() {
  emulate -L zsh
  local ip
  ip=$(curl -4 -fsS --max-time 4 https://ifconfig.me 2>/dev/null) \
    || ip=$(curl -4 -fsS --max-time 4 https://api.ipify.org 2>/dev/null)
  print -r -- "${ip:-unavailable}"
}

myip() {
  emulate -L zsh
  local v
  v=$(vpnip)
  print -r -- "local:  $(localip)"
  print -r -- "vpn:    ${v:--}"
  print -r -- "public: $(pubip)"
}

# ------------------------------------------------------------- encoding ----
genpass() {
  emulate -L zsh
  local n=${1:-32}
  [[ $n == <-> && $n -ge 8 ]] || { print -u2 "usage: genpass [length>=8]"; return 1; }
  openssl rand -base64 $(( n * 2 )) | tr -d '\n' | cut -c1-"$n"
  print
}

uuid() {
  cat /proc/sys/kernel/random/uuid 2>/dev/null || uuidgen
}

b64e() {
  if (( $# )); then
    print -rn -- "$*" | base64 -w0
  else
    base64 -w0
  fi
  print
}

b64d() {
  if (( $# )); then
    print -rn -- "$*" | base64 -d
  else
    base64 -d
  fi
  print
}

urlenc() {
  python3 -c 'import sys,urllib.parse as u; d=sys.stdin.read() if not sys.argv[1:] else " ".join(sys.argv[1:]); print(u.quote(d, safe=""))' "$@"
}

urldec() {
  python3 -c 'import sys,urllib.parse as u; d=sys.stdin.read() if not sys.argv[1:] else " ".join(sys.argv[1:]); print(u.unquote(d))' "$@"
}

json() {
  if has jq; then jq .; else python3 -m json.tool; fi
}

jwt() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: jwt <token>"; return 1; }
  python3 - "$1" <<'PY'
import base64, json, sys
parts = sys.argv[1].split('.')
for label, part in zip(('header', 'payload'), parts[:2]):
    part += '=' * (-len(part) % 4)
    try:
        data = json.loads(base64.urlsafe_b64decode(part))
    except Exception as exc:
        print(f'{label}: decode error: {exc}')
        continue
    print(f'{label}:')
    print(json.dumps(data, indent=2, ensure_ascii=False))
PY
}

# ---------------------------------------------------------------- notes ----
note() {
  emulate -L zsh
  local dir="$HOME/notes" file="$HOME/notes/notes.md"
  mkdir -p "$dir"
  if (( $# )); then
    printf '\n## %s\n\n%s\n' "$(date '+%Y-%m-%d %H:%M')" "$*" >> "$file"
    print -r -- "saved to $file"
  else
    "${EDITOR:-vim}" "$file"
  fi
}

# ------------------------------------------------------------ clipboard ----
clipcopy() {
  emulate -L zsh
  local data
  if (( $# )); then data="$*"; else data=$(cat); fi
  if (( $+commands[wl-copy] )); then
    print -rn -- "$data" | wl-copy
  elif (( $+commands[xclip] )); then
    print -rn -- "$data" | xclip -selection clipboard
  elif (( $+commands[xsel] )); then
    print -rn -- "$data" | xsel --clipboard --input
  else
    print -u2 "install wl-clipboard or xclip"
    return 1
  fi
}

clippaste() {
  emulate -L zsh
  if (( $+commands[wl-paste] )); then
    wl-paste --no-newline
  elif (( $+commands[xclip] )); then
    xclip -selection clipboard -o
  elif (( $+commands[xsel] )); then
    xsel --clipboard --output
  else
    print -u2 "install wl-clipboard or xclip"
    return 1
  fi
}

# ---------------------------------------------------------------- misc -----
path() { print -l -- $path }
zshbench() {
  emulate -L zsh
  local n=${1:-5} i start end
  for (( i = 1; i <= n; i++ )); do
    start=$EPOCHREALTIME
    zsh -i -c exit >/dev/null 2>&1
    end=$EPOCHREALTIME
    printf 'run %d: %.0f ms\n' "$i" $(( (end - start) * 1000 ))
  done
}
