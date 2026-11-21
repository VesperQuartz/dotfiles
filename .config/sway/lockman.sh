#!/bin/sh
wall="/home/brown/.local/share/wallpapers/wall/813227.jpg"
swayidle -w \
    timeout 1 'systemctl suspend' \
    resume 'killall -9 swayidle' \
    before-sleep "swaylock -i $wall" &
kill %%
