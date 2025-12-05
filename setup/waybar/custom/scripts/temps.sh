#!/bin/bash

THEME_FILE="$HOME/.config/omarchy/current/theme/gtk.css"

get_color() {
    grep -m 1 "@define-color $1 " "$THEME_FILE" | awk '{print $3}' | tr -d ';'
}

COLOR_CPU=$(get_color "color2")
COLOR_GPU=$(get_color "color5")
COLOR_SSD=$(get_color "color6")

[ -z "$COLOR_CPU" ] && COLOR_CPU="#80ff80"
[ -z "$COLOR_GPU" ] && COLOR_GPU="#ff80ff"
[ -z "$COLOR_SSD" ] && COLOR_SSD="#8080ff"

sensors | awk -F '[+.]' -v c_cpu="$COLOR_CPU" -v c_gpu="$COLOR_GPU" -v c_ssd="$COLOR_SSD" '
BEGIN {
    cpu_temp = "?"
    gpu_temp = "?"
    ssd_temps[0] = "?"
    ssd_count = 0
}

/Tctl|Package id/ {
    if (cpu_temp == "?") { cpu_temp = $2 }
}

/edge|temp1/ {
    if (gpu_temp == "?") { gpu_temp = $2 }
}

/Composite|temp3/ {
    if (!/k10temp|coretemp|Tctl/ && ssd_count < 2) {
        ssd_temps[ssd_count] = $2
        ssd_count++
    }
}

END {
    ssd_output = ""

    for (i = 0; i < ssd_count; i++) {
        ssd_output = ssd_output sprintf("<span color=\"%s\"> %d </span>%s° ", c_ssd, i, ssd_temps[i])
    }

    if (gpu_temp == "?") {
        gpu_display = ""
    } else {
        gpu_display = sprintf("<span color=\"%s\">󰍹</span> %s° ", c_gpu, gpu_temp)
    }

    print "<span color=\""c_cpu"\">󰍛</span> " cpu_temp"° " gpu_display ssd_output
}'
