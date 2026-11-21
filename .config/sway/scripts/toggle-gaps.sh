#!/bin/bash
current=$(swaymsg -t get_tree | jq -r '.. | select(.type? == "workspace") | select(.focused?) | .gaps_inner // 0')
if [ "$current" -eq 0 ]; then
  swaymsg gaps inner all set 8, gaps outer all set 2
else
  swaymsg gaps inner all set 0, gaps outer all set 0
fi