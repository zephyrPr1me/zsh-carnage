# 60-docker.zsh — docker / compose shortcuts.

alias dps='docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
alias dpsa='docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"'
alias di='docker images'
alias dimg='docker images'
alias dstop='docker stop'
alias dstart='docker start'
alias drm='docker rm'
alias drmi='docker rmi'
alias dvol='docker volume ls'
alias dnet='docker network ls'
alias dstats='docker stats --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}"'
alias dc='docker compose'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcl='docker compose logs -f --tail=200'
alias dcb='docker compose build'
alias dcp='docker compose pull'
alias dcr='docker compose restart'

dsh() {
  emulate -L zsh
  local c=${1:-}
  if [[ -z $c ]]; then
    (( $+commands[fzf] )) || { print -u2 "usage: dsh <container> [shell]"; return 1; }
    c=$(docker ps --format '{{.Names}}' | fzf --prompt 'container> ')
  fi
  [[ -n $c ]] || return 1
  docker exec -it "$c" "${2:-sh}"
}

dlog() {
  emulate -L zsh
  local c=${1:-}
  if [[ -z $c ]]; then
    (( $+commands[fzf] )) || { print -u2 "usage: dlog <container>"; return 1; }
    c=$(docker ps --format '{{.Names}}' | fzf --prompt 'container> ')
  fi
  [[ -n $c ]] || return 1
  docker logs -f --tail=200 "$c"
}

dip() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: dip <container>"; return 1; }
  docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}' "$1"
}

dport() {
  emulate -L zsh
  [[ -n $1 ]] || { print -u2 "usage: dport <container>"; return 1; }
  docker port "$1"
}

dstopall() {
  emulate -L zsh
  local ids
  ids=$(docker ps -q)
  [[ -n $ids ]] || { print -r -- "no running containers"; return 0; }
  print -r -- "$ids" | xargs -r docker stop
}

dprune() {
  emulate -L zsh
  print -r -- "This removes stopped containers, unused networks, images and build cache."
  read -q "reply?Continue? [y/N] " || { print; return 1; }
  print
  docker system prune -af --volumes
}
