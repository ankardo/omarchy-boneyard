#!/bin/bash

THEME_FILE="$HOME/.config/omarchy/current/theme/gtk.css"

SPOTIFY_COLOR=$(grep -E '@define-color color2' "$THEME_FILE" | awk -F '#' '{print "#"$2}' | tr -d '[:space:]' | tr -d ';')
[ -z "$SPOTIFY_COLOR" ] && SPOTIFY_COLOR="green"

PANGO_ICON="<span foreground='${SPOTIFY_COLOR}'></span>"

STATUS=$(playerctl --player=spotify status 2>/dev/null)
TEXT_OUTPUT=""

if [ "$STATUS" = "Playing" ]; then
    TEXT_OUTPUT=$(playerctl --player=spotify metadata --format " $PANGO_ICON {{artist}} - {{title}}")
elif [ "$STATUS" = "Paused" ]; then
    TEXT_OUTPUT=$(playerctl --player=spotify metadata --format " $PANGO_ICON {{artist}} - {{title}}")
fi

if [ -n "$TEXT_OUTPUT" ]; then
    echo "{\"text\": \"$TEXT_OUTPUT\"}"
fi
