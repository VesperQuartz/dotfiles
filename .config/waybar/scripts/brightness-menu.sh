#!/usr/bin/env bash
set -uo pipefail

current=$(brightnessctl -m | awk -F, '{ gsub(/%/, "", $4); print $4 }')
choice=$(printf '10\n25\n40\n50\n60\n75\n100\n' | wofi --dmenu --prompt "Brightness ${current}%") || exit 0
[ -n "${choice:-}" ] || exit 0
brightnessctl set "${choice}%"
