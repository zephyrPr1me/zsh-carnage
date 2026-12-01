#!/usr/bin/env bash
# install-tools.sh — optional packages for ~/.config/zsh.
# Review first, then run:  ./install-tools.sh
# Dry run:                 ./install-tools.sh --dry-run
set -uo pipefail

core=(
  git curl wget fzf ripgrep jq yq tmux
  fastfetch lazygit clang clangd clang-format make cmake tree-sitter-cli kubectl
  eza bat fd-find zoxide git-delta lsd
  zsh-autosuggestions zsh-syntax-highlighting
  shellcheck shfmt direnv
  htop btop tree unzip zip p7zip-full
  openssl gnupg openssh-client
  nmap netcat-openbsd socat tcpdump bind9-dnsutils whois
  python3 python3-pip python3-venv pipx
  golang-go
  docker.io docker-compose podman
  sqlite3 xclip wl-clipboard
)

pentest=(
  arp-scan masscan nikto gobuster ffuf sqlmap john hashcat wpscan
  wireshark tshark proxychains4 tor macchanger
  seclists wordlists exploitdb nuclei
  metasploit-framework
)

if [[ ${1:-} == --dry-run ]]; then
  printf 'sudo apt update\n'
  printf 'sudo apt install -y %s\n' "${core[*]}"
  printf 'sudo apt install -y %s\n' "${pentest[*]}"
  printf '# NOTE: LazyVim needs Neovim >= 0.11.2 (apt may ship older). See README.\n'
  exit 0
fi

sudo apt update || exit 1

echo "== core tools =="
if ! sudo apt install -y "${core[@]}"; then
  echo "batch failed; installing one by one"
  for p in "${core[@]}"; do
    sudo apt install -y "$p" || echo "!! skipped: $p"
  done
fi

echo
echo "== pentest tools (optional, press Ctrl-C to skip) =="
sleep 2
if ! sudo apt install -y "${pentest[@]}"; then
  echo "batch failed; installing one by one"
  for p in "${pentest[@]}"; do
    sudo apt install -y "$p" || echo "!! skipped: $p"
  done
fi

echo
echo "done. open a new terminal or run: exec zsh -l"
echo "note: LazyVim needs Neovim >= 0.11.2; if apt installed an older one, see README."
echo "check with: zsh-doctor"
