#!/usr/bin/env bash
#
# Автозапуск PipeWire + WirePlumber + PipeWire-Pulse для Artix Linux (без systemd).
# На Arch Linux (systemd) PipeWire управляется через systemd --user, поэтому скрипт просто выходит.
#

if [ -d /run/systemd/system ]; then
    exit 0
fi

# Убедимся, что есть D-Bus сессия
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v dbus-launch >/dev/null 2>&1; then
    eval "$(dbus-launch --sh-syntax)"
fi

start_if_not_running() {
    local bin="$1"
    if command -v "$bin" >/dev/null 2>&1 && ! pgrep -u "$UID" -x "$bin" >/dev/null 2>&1; then
        "$bin" >/dev/null 2>&1 &
    fi
}

start_if_not_running pipewire
sleep 0.5
start_if_not_running pipewire-pulse
start_if_not_running wireplumber
