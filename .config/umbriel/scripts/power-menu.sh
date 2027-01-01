#!/bin/bash
wall="/home/brown/.local/share/wallpapers/wall/813227.jpg"
choice=$(printf "Lock\nSuspend\nHibernate\nReboot\nShutdown\nExit Umbriel" | fuzzel -d -p "Power: ")
case "$choice" in
  Lock) umbriel msg session-lock ;;
  Suspend) systemctl suspend ;;
  Hibernate) systemctl hibernate ;;
  Reboot) systemctl reboot ;;
  Shutdown) systemctl poweroff ;;
  "Exit Umbriel") umbriel msg session-quit skip-confirmation ;;
esac
