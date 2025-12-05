#!/usr/bin/env bash
set -euo pipefail

GREEN="$(printf '\033[0;32m')"
YELLOW="$(printf '\033[0;33m')"
NC="$(printf '\033[0m')"

YES=0 DRYRUN=0
for arg in "$@"; do case "$arg" in --yes|-y) YES=1;; --dry-run) DRYRUN=1;; esac; done
run() { ((DRYRUN)) && echo "[DRY] $*" || "$@"; }

TARGET="$HOME/.config/omarchy/themes/boneyard"
LIST="${TARGET}/.installed_files"
CURRENT_LINK="$HOME/.config/omarchy/current/theme"
OMARCHY_ORIGINAL="$HOME/.local/share/omarchy/config"


run pkill -f glava || true
run pkill -f mpvpaper || true
# ----------------------- REMOVE BONEYARD -----------------------
run rm -rf "$TARGET" "${TARGET}.bak"

# ----------------------- REMOVE ONLY BONEYARD'S FILES (protect monitor configs) -----------------------
[[ -f "$LIST" ]] && while IFS= read -r file; do
    [[ -n "$file" && -e "$file" ]] || continue
    if [[ "$file" =~ \.config/hypr/(hyprland\.conf|monitors?\.conf)$ ]]; then
        continue
    fi
    run rm -rf "$file" 2>/dev/null
done < "$LIST"

# ----------------------- RESTORE BACKUPS (protect monitor configs) -----------------------
[[ -f "$TARGET/.backup_registry" ]] && while IFS= read -r f; do
    [[ -n "$f" && -e "${f}.bak" ]] || continue
    if [[ "$f" =~ \.config/hypr/(hyprland\.conf|monitors?\.conf)$ ]]; then
        continue
    fi
    run rm -rf "$f"
    run mv "${f}.bak" "$f"
done < "$TARGET/.backup_registry" 2>/dev/null || true

# ----------------------- FORCE WAYBAR BACK TO TOKYO-NIGHT -----------------------
[[ -d "$OMARCHY_ORIGINAL/waybar" ]] && {
    run rm -rf "$HOME/.config/waybar"
    run cp -a "$OMARCHY_ORIGINAL/waybar" "$HOME/.config/waybar"
}

# ----------------------- CLEAN GLAVA AUTOSTART -----------------------
[[ -f "$HOME/.config/hypr/autostart.conf" ]] && \
    run sed -i '/exec-once.*glava/d' "$HOME/.config/hypr/autostart.conf"

# ----------------------- REMOVE PACKAGES IF REQUESTED -----------------------
(( YES )) && command -v yay >/dev/null && {
    PKGS=()
    for p in glava spicetify-cli privacy-dots vesktop; do
        yay -Qi "$p" &>/dev/null && PKGS+=("$p")
    done
    (( ${#PKGS[@]} )) && run yay -Rns --noconfirm "${PKGS[@]}"
}

# ----------------------- SWITCH TO TOKYO-NIGHT + RESTART WAYBAR -----------------------
(( ! DRYRUN )) && {
    [[ -d "$HOME/.config/omarchy/themes/tokyo-night" ]] && \
        ln -nsf "$HOME/.config/omarchy/themes/tokyo-night" "$CURRENT_LINK"

    pkill -x waybar || true
    sleep 0.6
    nohup waybar >/dev/null 2>&1 &
}

# ----------------------- DONE -----------------------
echo -e "${GREEN}PURGE COMPLETED${NC}"
(( DRYRUN )) && echo -e "${YELLOW}(--dry-run: nothing happened)${NC}"
