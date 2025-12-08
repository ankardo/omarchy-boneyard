#!/bin/bash
pkill -x swaybg

hyprpm reload
for i in {1..20}; do
    if hyprctl plugin list | grep -q "hyprwinwrap"; then
        break
    fi
    sleep 0.3
done
uwsm-app -- glava >/dev/null 2>&1 &
