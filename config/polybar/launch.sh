#!/usr/bin/env bash

# Terminate already running bar instances
polybar-msg cmd quit >/dev/null 2>&1 || true
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Launch polybar
polybar main 2>&1 | tee -a /tmp/polybar.log & disown
