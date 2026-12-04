#!/usr/bin/env bash
#
# install.sh — автоустановщик dotfiles для Arch Linux и Artix Linux
# i3wm + polybar + rofi + picom + alacritty + fastfetch + dunst + wallpapers + SDDM (star-rail) + PipeWire/polkit
#
# Запуск:
#   ./install.sh            # полная установка (пакеты + конфиги + обои + SDDM)
#   ./install.sh --no-pkgs  # без установки пакетов через pacman
#   ./install.sh --no-sddm  # без установки темы SDDM
#

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="${HOME}/.config"
INSTALL_PKGS=true
INSTALL_SDDM=true

for arg in "$@"; do
    case "$arg" in
        --no-pkgs) INSTALL_PKGS=false ;;
        --no-sddm) INSTALL_SDDM=false ;;
        -h|--help)
            echo "Использование: $0 [--no-pkgs] [--no-sddm]"
            echo "  --no-pkgs   Пропустить установку пакетов через pacman"
            echo "  --no-sddm   Пропустить установку темы SDDM"
            exit 0
            ;;
        *)
            echo "Неизвестный аргумент: $arg"
            exit 1
            ;;
    esac
done

info() { echo -e "\033[1;32m[+]\033[0m $*"; }
warn() { echo -e "\033[1;33m[!]\033[0m $*"; }
fail() { echo -e "\033[1;31m[×]\033[0m $*"; exit 1; }

# --- Проверка пользователя ---
if [ "$(id -u)" -eq 0 ]; then
    fail "Не запускай скрипт от root. Запусти от обычного пользователя."
fi

# --- Проверка ОС (Arch / Artix) ---
if ! command -v pacman >/dev/null 2>&1; then
    fail "pacman не найден. Скрипт предназначен для Arch Linux и Artix Linux."
fi

DISTRO="unknown"
if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    DISTRO="${ID:-unknown}"
fi

IS_ARTIX=false
case "$DISTRO" in
    arch)
        info "Обнаружена ОС: Arch Linux (systemd)"
        ;;
    artix)
        IS_ARTIX=true
        info "Обнаружена ОС: Artix Linux (non-systemd)"
        ;;
    *)
        warn "Обнаружена Arch-based ОС (${DISTRO}). Продолжаю установку через pacman..."
        [ ! -d /run/systemd/system ] && IS_ARTIX=true
        ;;
esac

# --- Пакеты ---
PACKAGES=(
    # WM и окружение
    i3-wm
    i3lock
    polybar
    rofi
    picom
    alacritty
    fastfetch
    dunst
    feh
    fish
    maim
    xclip
    xss-lock
    dex
    network-manager-applet
    # Polkit (GNOME агент аутентификации)
    polkit
    polkit-gnome
    # Звук (PipeWire + WirePlumber)
    pipewire
    pipewire-pulse
    pipewire-alsa
    pipewire-jack
    wireplumber
    pavucontrol
    # Xorg утилиты и шрифты
    xorg-xrandr
    xorg-setxkbmap
    ttf-jetbrains-mono-nerd
    noto-fonts
    papirus-icon-theme
    fontconfig
)

if [ "$INSTALL_SDDM" = true ]; then
    PACKAGES+=(
        sddm
        qt6-multimedia
        qt6-multimedia-ffmpeg
        qt6-declarative
        qt6-svg
    )
fi

NEED_SUDO=false
if [ "$INSTALL_PKGS" = true ] || [ "$INSTALL_SDDM" = true ]; then
    NEED_SUDO=true
fi

if [ "$NEED_SUDO" = true ]; then
    info "Проверка sudo-доступа..."
    if ! sudo -v 2>/dev/null; then
        fail "Нужен sudo для установки пакетов и темы SDDM."
    fi
fi

if [ "$INSTALL_PKGS" = true ]; then
    info "Обновление базы пакетов и установка зависимостей..."
    sudo pacman -Syu --needed --noconfirm "${PACKAGES[@]}" || {
        warn "Часть пакетов не удалось установить одной командой, пробую по одному..."
        for pkg in "${PACKAGES[@]}"; do
            sudo pacman -S --needed --noconfirm "$pkg" || warn "  Не удалось установить: $pkg"
        done
    }
else
    warn "Установка пакетов пропущена (--no-pkgs)."
fi

# --- Бэкап ---
BACKUP_TS="$(date +%Y%m%d%H%M%S)"
backup_existing() {
    local target="$1"
    if [ -e "$target" ]; then
        local backup="${target}.bak.${BACKUP_TS}"
        cp -r "$target" "$backup"
        warn "Бэкап: $target -> $backup"
    fi
}

# --- Установка конфигов ---
info "Установка конфигов в ${CONFIG_DIR}..."
mkdir -p "$CONFIG_DIR"

CONFIG_DIRS=(i3 polybar rofi picom alacritty fastfetch dunst)
for dir in "${CONFIG_DIRS[@]}"; do
    if [ -d "$DOTFILES_DIR/config/$dir" ]; then
        backup_existing "$CONFIG_DIR/$dir"
        rm -rf "$CONFIG_DIR/$dir"
        cp -r "$DOTFILES_DIR/config/$dir" "$CONFIG_DIR/$dir"
        info "  $dir установлен"
    fi
done

# Права на исполняемые скрипты
chmod +x "$CONFIG_DIR/i3/"*.sh 2>/dev/null || true
chmod +x "$CONFIG_DIR/polybar/launch.sh" 2>/dev/null || true

# --- Обои и экран блокировки ---
info "Установка обоев..."
if [ -f "$DOTFILES_DIR/wallpapers/wallpaper.png" ]; then
    backup_existing "${HOME}/wallpaper.png"
    cp "$DOTFILES_DIR/wallpapers/wallpaper.png" "${HOME}/wallpaper.png"
    info "  wallpaper.png -> ${HOME}/wallpaper.png"
fi

if [ -f "$DOTFILES_DIR/wallpapers/lock.png" ]; then
    backup_existing "${HOME}/lock.png"
    cp "$DOTFILES_DIR/wallpapers/lock.png" "${HOME}/lock.png"
    info "  lock.png -> ${HOME}/lock.png"
fi

# --- Тема SDDM (Honkai: Star Rail) ---
if [ "$INSTALL_SDDM" = true ] && [ -d "$DOTFILES_DIR/sddm/themes/star-rail" ]; then
    info "Установка темы SDDM (star-rail)..."
    sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
    sudo rm -rf /usr/share/sddm/themes/star-rail
    sudo cp -r "$DOTFILES_DIR/sddm/themes/star-rail" /usr/share/sddm/themes/star-rail
    sudo cp "$DOTFILES_DIR/sddm/theme.conf" /etc/sddm.conf.d/theme.conf
    info "  Тема SDDM star-rail установлена и активирована в /etc/sddm.conf.d/theme.conf"
fi

# --- Шрифты ---
if [ -d "$DOTFILES_DIR/fonts" ] && [ "$(ls -A "$DOTFILES_DIR/fonts" 2>/dev/null)" ]; then
    FONT_DIR="${HOME}/.local/share/fonts"
    mkdir -p "$FONT_DIR"
    cp -r "$DOTFILES_DIR/fonts/"* "$FONT_DIR/"
    info "Обновление кэша шрифтов..."
    fc-cache -fv >/dev/null 2>&1 || true
fi

# --- Настройка PipeWire и polkit ---
if [ "$IS_ARTIX" = true ]; then
    info "Artix Linux: автозапуск PipeWire (pipewire, pipewire-pulse, wireplumber) и polkit-gnome настроен через i3 (~/.config/i3/start-audio.sh)."
    if [ -n "${DISPLAY:-}" ]; then
        "$CONFIG_DIR/i3/start-audio.sh" &
    fi
else
    if command -v systemctl >/dev/null 2>&1; then
        info "Arch Linux: включение пользовательских сервисов PipeWire..."
        systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service 2>/dev/null || \
            warn "Не удалось включить pipewire через systemctl --user (включится после входа в сессию)."
    fi
fi

# --- Применение обоев и перезагрузка i3 (если запущена X-сессия) ---
if [ -n "${DISPLAY:-}" ]; then
    if command -v feh >/dev/null 2>&1 && [ -f "${HOME}/wallpaper.png" ]; then
        feh --bg-fill "${HOME}/wallpaper.png" 2>/dev/null || true
    fi
    if command -v i3-msg >/dev/null 2>&1 && pgrep -x i3 >/dev/null 2>&1; then
        i3-msg reload >/dev/null 2>&1 || true
        info "Конфиг i3 перезагружен."
    fi
fi

echo ""
info "Готово! Все конфиги успешно установлены."
info "Перезайди в сессию i3 (или нажми Mod4+Shift+r), чтобы применить все изменения."
