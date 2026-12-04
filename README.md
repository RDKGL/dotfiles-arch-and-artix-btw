# Dotfiles (Arch & Artix Linux)

Конфигурация окружения на базе **i3wm** для **Arch Linux** и **Artix Linux**.

## Что внутри

- **WM:** `i3wm` (`config`, `powermenu.sh`, `brightness.sh`, `alttab.sh`, `start-audio.sh`)
- **Панель:** `polybar` (`config.ini`, `launch.sh`)
- **Лаунчер:** `rofi` (`config.rasi`)
- **Композитор:** `picom` (`picom.conf`)
- **Терминал:** `alacritty` (`alacritty.toml`, оболочка `fish`)
- **Системная инфа:** `fastfetch` (`config.jsonc`, `logo.txt`)
- **Уведомления:** `dunst`
- **Обои:** `wallpapers/wallpaper.png`, `wallpapers/lock.png`
- **SDDM:** тема `star-rail` (Honkai: Star Rail, Qt6) + `/etc/sddm.conf.d/theme.conf`
- **Звук и Polkit (Arch & Artix):** `pipewire` + `pipewire-pulse` + `wireplumber` + `polkit-gnome` (на Artix звук поднимается автоматически через `config/i3/start-audio.sh` без systemd)

## Быстрая установка

```bash
git clone https://github.com/RDKGL/dotfiles-arch-and-artix-btw.git ~/dotfiles-arch-and-artix-btw
cd ~/dotfiles-arch-and-artix-btw
chmod +x install.sh
./install.sh
```

Если нужно установить только конфиги и обои без установки пакетов через `pacman`:

```bash
./install.sh --no-pkgs
```

> Скрипт автоматически делает резервные копии (`*.bak.<timestamp>`) всех существующих конфигов перед заменой.
