# 50-net.zsh — DNS, HTTP, TLS and local network helpers.

dnsq() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: dnsq <name> [type]"; return 1; }
  dig +short "$1" "${2:-A}"
}
dns()   { dnsq "$1" A; }
daaaa() { dnsq "$1" AAAA; }
dmx()   { dnsq "$1" MX; }
dnsns() { dnsq "$1" NS; }
dtxt()  { dnsq "$1" TXT; }
dcname(){ dnsq "$1" CNAME; }
dsoa()  { dnsq "$1" SOA; }
drdns() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: drdns <ip>"; return 1; }
  dig +short -x "$1"
}

httphead() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: httphead <url>"; return 1; }
  curl -fsSIL --max-time 10 "$1"
}

httpstatus() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: httpstatus <url>"; return 1; }
  curl -o /dev/null -sS -w '%{http_code} %{url_effective}\n' --max-time 10 "$1"
}

tlscert() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: tlscert <host> [port]"; return 1; }
  local host=$1 port=${2:-443}
  openssl s_client -connect "$host:$port" -servername "$host" </dev/null 2>/dev/null \
    | openssl x509 -noout -subject -issuer -dates -fingerprint -sha256
}

portcheck() {
  emulate -L zsh
  [[ -n $1 && -n $2 ]] || { print -u2 "usage: portcheck <host> <port>"; return 1; }
  nc -zvw2 "$1" "$2"
}

trace() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: trace <host>"; return 1; }
  if has mtr; then
    mtr -rwzbc 20 "$1"
  elif has traceroute; then
    traceroute "$1"
  elif has tracepath; then
    tracepath "$1"
  else
    print -u2 "install mtr-tiny, traceroute or iputils-tracepath"
    return 1
  fi
}

sweep() {
  emulate -L zsh
  local cidr=$1
  if [[ -z $cidr ]]; then
    cidr=$(command ip -4 -o addr show scope global 2>/dev/null \
      | awk 'NR==1 {print $4}' | cut -d/ -f1)
    [[ -n $cidr ]] && cidr="${cidr%.*}.0/24"
  fi
  [[ -n $cidr ]] || { print -u2 "usage: sweep [cidr]"; return 1; }
  print -r -- "sweeping $cidr"
  nmap -sn "$cidr"
}

listen() {
  emulate -L zsh
  local port=${1:-4444}
  [[ $port == <-> ]] || { print -u2 "usage: listen [port]"; return 1; }
  print -r -- "listening on 0.0.0.0:$port"
  nc -lvnp "$port"
}

geoip() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: geoip <ip|domain>"; return 1; }
  curl -fsS --max-time 8 "https://ipinfo.io/$1/json" | json
}

# Quick port scan without the full `scan` wrapper
nq() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: nq <host>"; return 1; }
  nmap -T4 --top-ports 1000 -sV -sC "$1"
}
