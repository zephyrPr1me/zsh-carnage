# Zsh: dev + cybersecurity setup

Полностью модульный конфиг zsh для Parrot Security: разработка, пентест,
автоматизация, кастомный промпт без starship.

Логин-шелл уже `/usr/bin/zsh` — менять через `chsh` не нужно.

## Структура

```
~/.zshrc                       # тонкий загрузчик
~/.zprofile                    # PATH/окружение для login-шеллов
~/.config/zsh/
├── conf.d/
│   ├── 00-env.zsh             # PATH, XDG, EDITOR, pager, bat/fd, цвета
│   ├── 05-options.zsh         # опции zsh
│   ├── 10-history.zsh         # общая история на 200k
│   ├── 15-keybindings.zsh     # emacs-клавиши + виджеты
│   ├── 20-completion.zsh      # compinit, кэш, fuzzy-матчинг
│   ├── 25-plugins.zsh         # fzf, autosuggestions, zoxide, direnv, fnm
│   ├── 30-aliases.zsh         # алиасы
│   ├── 35-git.zsh             # git-алиасы и функции
│   ├── 40-functions.zsh       # файлы, архивы, fzf, сеть, кодирование
│   ├── 45-dev.zsh             # python/node/rust/go, ssh, tmux, проекты
│   ├── 48-doctor.zsh          # zsh-doctor
│   ├── 50-net.zsh             # DNS, HTTP, TLS, sweep, listen
│   ├── 55-security.zsh        # scan, gobuster/ffuf, revshell, hashing
│   ├── 60-docker.zsh          # docker/compose
│   ├── 70-prompt.zsh          # кастомный промпт + zprompt
│   ├── 80-hooks.zsh           # auto-ls, auto-venv, title, ssh-agent
│   ├── 95-syntax.zsh          # подсветка
│   └── 99-local.zsh           # подключает local.zsh (всегда последний)
├── prompt.conf                # настройки промпта
├── local.zsh                  # твои личные переопределения
├── install-tools.sh           # опциональные пакеты (sudo)
└── README.md
```

Старый `.zshrc` сохранён рядом как `.zshrc.bak.<timestamp>`.

## Установка утилит

Сначала посмотреть, что будет установлено:

```sh
~/.config/zsh/install-tools.sh --dry-run
```

Потом запустить (потребуется sudo):

```sh
~/.config/zsh/install-tools.sh
```

Скрипт ставит core-набор и отдельно pentest-набор. Можно прервать Ctrl-C
после core. Проверка:

```sh
zsh-doctor
```

После установки плагинов:

```sh
exec zsh -l
```

На Debian/Parrot пакет `bat` даёт команду `batcat`, а `fd-find` — `fdfind`.
Конфиг определяет это автоматически (`BAT_BIN`, `FD_BIN`).

## Промпт

Формат ровно такой:

```
(OS-logo)[username]-[hostname]-[local-ip]-[current-path]
|-❯
```

Справа (RPROMPT): git-ветка и `*`/`+` (изменения), venv, длительность
команды, код возврата, фоновые задачи, опционально время.

Настройка на лету:

```sh
zprompt show
zprompt style nerd|emoji|ascii|auto
zprompt ip on|off
zprompt ipmode route|lan|vpn
zprompt dirty on|off        # * в git; off = быстрее в больших репо
zprompt git on|off
zprompt venv on|off
zprompt duration on|off
zprompt status on|off
zprompt jobs on|off
zprompt time on|off
zprompt refresh             # пересчитать IP
zprompt edit                # открыть prompt.conf
```

Настройки хранятся в `~/.config/zsh/prompt.conf`. `style=auto` выбирает
nerd-глифы, если в системе найден Nerd Font, иначе emoji. Для `ascii`
используется `>` вместо `❯` (ни `%`, ни `$` не используются).

IP по умолчанию — адрес основного маршрута (`ip route get 1.1.1.1`),
кэш 30 секунд. `lan` — первый глобальный интерфейс, `vpn` — tun/tap/wg.

## Клавиши

| Клавиши | Действие |
|---|---|
| ↑ / ↓ | поиск по истории с учётом набранного префикса |
| Ctrl-R | fzf-поиск по истории |
| Ctrl-T | fzf-выбор файла и вставка пути |
| Alt-C | fzf-переход в каталог |
| Ctrl-Space | принять autosuggestion |
| Ctrl-X Ctrl-E | редактировать строку в `$EDITOR` |
| Ctrl-X a | раскрыть алиас под курсором |
| Shift-Tab | обратный выбор в меню автодополнения |
| Ctrl-←/→ | слово назад/вперёд |
| Ctrl-Backspace | удалить слово |

`**<Tab>` — fzf-дополнение путей (если установлен fzf).

## Автоматизация

- `cd` показывает содержимое каталога (eza, если есть).
- При входе в каталог автоматически активируется `.venv`/`venv`
  (поиск до 3 уровней вверх), при выходе — `deactivate`.
- Один общий `ssh-agent` через `~/.ssh/agent.sock`; ключи не добавляются
  автоматически (безопасно), используй `agent-add`.
- `fnm` переключает Node по `.node-version`/`.nvmrc`/`package.json`.
- `zoxide` (`z`, `zi`) и `direnv` подключаются, если установлены.
- Заголовок терминала: `user@host: path`.
- История: 200k строк, общая между сессиями, без дублей; команды,
  начинающиеся с пробела, не сохраняются (удобно для секретов).

Отключить в `local.zsh`:

```zsh
ZSH_AUTO_LS=0
ZSH_AUTO_VENV=0
ZSH_AUTO_TITLE=0
ZSH_AUTO_SSH_AGENT=0
```

## Полезное

### Файлы и поиск

```sh
mkcd dir            # создать и войти
take dir            # то же
up 2                # подняться на 2 уровня
extract file.tar.gz # распаковать почти любой архив
mkarchive out.tar.gz dir1 dir2
backup ~/Projects/x # архив в ~/backups
fcd                 # fzf-переход
fkill               # fzf-выбор процесса и kill
fopen               # fzf-выбор файла и xdg-open
serve 8080          # http.server на 127.0.0.1
serve 8080 -a       # на 0.0.0.0 (осторожно)
```

### Git

`gs ga gaa gc gcm gd gl gp gpl gf gco gcb gb gr grh gst gstp gclean`,
`groot`, `gclone`, `gnew`, `gundo`, `gsync`, `gbclean`, `gpr`, `gsearch`, `fbr`.

### Python / Node / Rust / Go

`venv`, `va`, `pyclean`, `uvvenv`, `uvsync`, `uvrun`, `uvi`,
`ni nr nrd nrb nrt`, `cb cr ct cc ccl`, `gor gob got gov`.

### SSH / tmux

`sshkey`, `sshl`, `agent-add`, `agent-list`,
`ta tl tn tk` (tmux attach/list/new/kill).

### Сеть

`myip`, `localip`, `pubip`, `vpnip`, `netinfo`, `ports`,
`dns <name>`, `dmx`, `dtxt`, `dnsns`, `drdns <ip>`,
`httphead`, `httpstatus`, `tlscert host [port]`, `portcheck host port`,
`trace`, `sweep [cidr]`, `listen [port]`, `geoip <ip>`.

### Пентест

```sh
scan 10.10.10.5             # quick: top-1000 + версии + default scripts
scan 10.10.10.5 full        # все порты
scan 10.10.10.5 udp|vuln|web
nq host                     # быстрый nmap
nf nu nv nweb host          # обёртки над scan

gbdir https://host [wordlist]
gbdns domain [wordlist]
ffufdir https://host [wordlist]
ffufvhost https://host domain [wordlist]
wordlists                  # список словарей
rockyou                    # путь к rockyou.txt

revshell 10.10.14.2 4444   # bash/python/nc/php/perl/powershell
listen 4444
sniff [iface]              # sudo tcpdump
pcap [iface]               # запись в pcap
proxy command...           # proxychains4

hashsum file...            # md5/sha1/sha256/sha512
hashstr 'text'
b64e / b64d
urlenc / urldec
hexenc / hexdec
jwt <token>
```

Результаты `scan` складываются в `~/scans/<target>-<timestamp>/`
(`.nmap`, `.gnmap`, `.xml`). По умолчанию nmap идёт без sudo; чтобы
разрешить `-sS` и подобное — `ZSH_SCAN_SUDO=1` в `local.zsh`.

> `revshell`, `scan`, `sniff` и т.п. — только для авторизованных целей
> и собственных лабораторий.

### Docker

`dps dpsa di dstop dstart drm drmi dvol dnet dstats`,
`dc dcu dcd dcl dcb dcp dcr`, `dsh`, `dlog`, `dip`, `dport`,
`dstopall`, `dprune` (с подтверждением).

### Система

`sysinfo`, `mem`, `ports`, `zshbench`, `zsh-doctor`, `reload`,
`zshconf`, `zshdocs`.

## Производительность

```sh
zshbench          # 5 замеров запуска
zshbench 10
```

Если в больших git-репозиториях подтормаживает:

```sh
zprompt dirty off
```

`compinit` кэшируется в `~/.cache/zsh/zcompdump-*`; при добавлении
новых completion-файлов удали кэш и перезапусти шелл:

```sh
rm -f ~/.cache/zsh/zcompdump-*
exec zsh -l
```

Диагностика запуска:

```sh
zsh -xv -i -c exit 2> /tmp/zsh-trace.log
```

## Кастомизация

Всё личное — в `~/.config/zsh/local.zsh` (примеры внутри).
Модули можно править напрямую; `local.zsh` подключается последним.

## Откат

```sh
ls ~/.zshrc.bak.*
cp ~/.zshrc.bak.<timestamp> ~/.zshrc
rm -rf ~/.config/zsh ~/.zprofile
exec zsh -l
```
