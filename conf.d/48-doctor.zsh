# 48-doctor.zsh — environment check + install hints (no sudo, no changes).

zsh-doctor() {
  emulate -L zsh
  local -a cmds=(
    git curl wget fzf rg jq yq tmux nvim vim htop btop tree
    fastfetch lazygit clang clangd clang-format make cmake tree-sitter kubectl
    eza bat fd zoxide delta lsd
    unzip zip 7z tar openssl gpg ssh nmap nc socat tcpdump dig whois
    python3 pip3 node npm go cargo docker podman
    arp-scan masscan nikto gobuster ffuf sqlmap john hashcat wpscan
    msfconsole burpsuite wireshark tshark sqlite3 xclip
    shellcheck shfmt direnv
  )
  local -A apt=(
    git git curl curl wget wget fzf fzf rg ripgrep jq jq yq yq tmux tmux
    nvim neovim vim vim htop htop btop btop tree tree
    fastfetch fastfetch lazygit lazygit clang clang clangd clangd
    clang-format clang-format make make cmake cmake
    tree-sitter tree-sitter-cli kubectl kubectl
    eza eza bat bat fd fd-find zoxide zoxide delta git-delta lsd lsd
    unzip unzip zip zip 7z p7zip-full tar tar openssl openssl gpg gnupg
    ssh openssh-client nmap nmap nc netcat-openbsd socat socat
    tcpdump tcpdump dig bind9-dnsutils whois whois
    python3 python3 pip3 python3-pip node nodejs npm npm go golang-go
    cargo cargo docker docker.io podman podman
    arp-scan arp-scan masscan masscan nikto nikto gobuster gobuster
    ffuf ffuf sqlmap sqlmap john john hashcat hashcat wpscan wpscan
    msfconsole metasploit-framework burpsuite burpsuite
    wireshark wireshark tshark tshark sqlite3 sqlite3 xclip xclip
    shellcheck shellcheck shfmt shfmt direnv direnv
  )

  local cmd missing=() ok=0 bad=0
  print -r -- "== commands =="
  for cmd in "${cmds[@]}"; do
    local present=0
    case $cmd in
      bat) (( $+commands[bat] || $+commands[batcat] )) && present=1 ;;
      fd)  (( $+commands[fd]  || $+commands[fdfind] )) && present=1 ;;
      *)   (( $+commands[$cmd] )) && present=1 ;;
    esac
    if (( present )); then
      printf '  %-14s ok\n' "$cmd"
      (( ok++ ))
    else
      printf '  %-14s MISSING\n' "$cmd"
      (( bad++ ))
      missing+=("${apt[$cmd]:-$cmd}")
    fi
  done

  print -r -- $'\n== shell =='
  print -r -- "  zsh:    $ZSH_VERSION"
  if (( $+commands[nvim] )); then
    local nvver
    nvver=$(command nvim --version 2>/dev/null | head -1 | awk '{print $2}')
    nvver=${nvver#v}
    autoload -Uz is-at-least
    if is-at-least 0.11.2 "$nvver"; then
      print -r -- "  nvim:   $nvver (ok)"
    else
      print -r -- "  nvim:   $nvver (need >= 0.11.2 for LazyVim)"
    fi
  fi
  print -r -- "  config: $ZSH_CONFIG_DIR"
  print -r -- "  style:  $ZSH_PROMPT_STYLE (detected: ${_zsh_prompt_detected_style:-?})"
  print -r -- "  locale: ${LANG:-unset}"

  print -r -- $'\n== optional plugins =='
  local f
  for f in \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  do
    [[ -r $f ]] && print -r -- "  ok      $f" || print -r -- "  MISSING $f"
  done

  print -r -- $'\n== result =='
  print -r -- "  present: $ok   missing: $bad"
  if (( ${#missing} )); then
    print -r -- $'\nInstall missing packages (review first):'
    print -r -- "  sudo apt install ${(u)missing[*]}"
    print -r -- $'\nOr run: '"$ZSH_CONFIG_DIR/install-tools.sh --dry-run"
  fi
}
