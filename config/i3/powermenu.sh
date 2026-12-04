#!/usr/bin/env bash

options="  Выключить\n  Перезагрузить\n  Заблокировать\n  Выйти из i3"

chosen=$(echo -e "$options" | rofi -dmenu -i -p "Система" \
  -theme-str '
    window {
      width: 320px;
      background-color: #15121e;
      border: 2px;
      border-color: #a78bfa;
      border-radius: 10px;
      padding: 12px;
    }
    mainbox { background-color: transparent; children: [inputbar, listview]; spacing: 10px; }
    inputbar { background-color: #1b1726; text-color: #e2ddf0; border-radius: 6px; padding: 8px 12px; children: [prompt]; }
    prompt { background-color: transparent; text-color: #a78bfa; font: "Sans Bold 11"; }
    listview { background-color: transparent; lines: 4; spacing: 6px; }
    element { background-color: transparent; text-color: #e2ddf0; padding: 8px 12px; border-radius: 6px; }
    element selected { background-color: #282238; text-color: #ffffff; }
  ')

case "$chosen" in
  *"Выключить"*)
    if command -v systemctl >/dev/null 2>&1; then
      systemctl poweroff
    elif command -v loginctl >/dev/null 2>&1; then
      loginctl poweroff
    else
      poweroff
    fi
    ;;
  *"Перезагрузить"*)
    if command -v systemctl >/dev/null 2>&1; then
      systemctl reboot
    elif command -v loginctl >/dev/null 2>&1; then
      loginctl reboot
    else
      reboot
    fi
    ;;
  *"Заблокировать"*) i3lock -i "$HOME/lock.png" ;;
  *"Выйти"*) i3-msg exit ;;
esac
