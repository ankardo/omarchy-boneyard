#!/bin/bash

pkill -x glava
pkill -x mpvpaper
pkill -x swaybg

hyprlock

pkill -x swaybg
uwsm-app -- mpvpaper -s -o "no-audio --hwdec=auto --vo=gpu --loop --profile=fast panscan=1.0" '*' $HOME/.config/omarchy/current/theme/backgrounds/live
uwsm-app -- glava >/dev/null 2>&1 &

