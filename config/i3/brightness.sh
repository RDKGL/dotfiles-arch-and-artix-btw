#!/usr/bin/env bash
state_file="/tmp/hdmi_brightness"
cur=$(cat "$state_file" 2>/dev/null || echo "1.0")

if [ "$1" = "up" ]; then
  new=$(awk "BEGIN { v=$cur+0.1; if (v>1.0) v=1.0; printf \"%.1f\", v }")
else
  new=$(awk "BEGIN { v=$cur-0.1; if (v<0.2) v=0.2; printf \"%.1f\", v }")
fi

echo "$new" > "$state_file"
xrandr --output HDMI-1 --brightness "$new" 2>/dev/null
xrandr --output HDMI-2 --brightness "$new" 2>/dev/null
