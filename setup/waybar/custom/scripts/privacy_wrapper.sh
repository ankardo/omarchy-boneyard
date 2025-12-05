#!/bin/bash
OMARCHY_PATH=${OMARCHY_PATH:-$HOME/.config/omarchy}
REC_SCRIPT_PATH="$OMARCHY_PATH/default/waybar/indicators/screen-recording.sh"
THEME_FILE="$HOME/.config/omarchy/current/theme/gtk.css"

get_color() {
    grep -m 1 "@define-color $1" "$THEME_FILE" | awk -F '#' '{print "#"$2}' | tr -d '[:space:]' | tr -d ';';
}

COLOR_RED=$(get_color "color1"); [ -z "$COLOR_RED" ] && COLOR_RED="red"
COLOR_GREEN=$(get_color "color2"); [ -z "$COLOR_GREEN" ] && COLOR_GREEN="green"
COLOR_YELLOW=$(get_color "color3"); [ -z "$COLOR_YELLOW" ] && COLOR_YELLOW="yellow"
COLOR_BLUE=$(get_color "color4"); [ -z "$COLOR_BLUE" ] && COLOR_BLUE="blue"

MIC_ICON_ACTIVE="<span size='18000' foreground='$COLOR_GREEN'></span>"
MIC_ICON_MUTED="<span size='18000' foreground='$COLOR_RED'></span>"
CAM_ICON_CODE="<span size='18000' foreground='$COLOR_YELLOW'></span>"
SHARE_ICON_CODE="<span size='18000' foreground='$COLOR_BLUE'>󰍹</span>"
REC_ICON_CODE="<span size='18000' foreground='$COLOR_RED'>●</span>"

MUTE_STATUS=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep 'MUTED')

if [ -f "$REC_SCRIPT_PATH" ]; then
    REC_STATUS_RAW=$("$REC_SCRIPT_PATH" 2>/dev/null)
else
    REC_STATUS_RAW=""
fi
OUTPUT=$(privacy-dots 2>/dev/null)
ICONS=""
NEW_CLASSES="privacydot"

REC_STATUS=$(echo "$REC_STATUS_RAW" | tr -d '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')

if [[ $OUTPUT == *"mic-on"* ]]; then
    if [ -n "$MUTE_STATUS" ]; then
        ICONS+="$MIC_ICON_MUTED "
        NEW_CLASSES+=" mic-muted"
    else
        ICONS+="$MIC_ICON_ACTIVE "
        NEW_CLASSES+=" mic-on"
    fi
fi

ICONS=$(echo "$ICONS" | sed 's/ $//')

if [ -n "$ICONS" ]; then
    echo "$OUTPUT" | jq \
        --arg icons "$ICONS" \
        --arg classes "$NEW_CLASSES" \
        '. + {text: $icons, class: $classes}' | tr -d '\n'
else
    echo ""
fi
