#!/bin/bash
wall="/home/brown/.local/share/wallpapers/wall/813227.jpg"
choice=$(printf "Lock\nSuspend\nHibernate\nReboot\nShutdown\nExit Sway" | fuzzel -d -p "Power: ")
case "$choice" in
  Lock) swaylock -i "$wall" ;;
  Suspend) systemctl suspend ;;
  Hibernate) systemctl hibernate ;;
  Reboot) systemctl reboot ;;
  Shutdown) systemctl poweroff ;;
  "Exit Sway") swaymsg exit ;;
esac