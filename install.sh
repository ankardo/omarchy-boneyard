#!/usr/bin/env bash
set -euo pipefail

GREEN="$(printf '\033[0;32m')"
RED="$(printf '\033[0;31m')"
YELLOW="$(printf '\033[0;33m')"
NC="$(printf '\033[0m')"

CONFIG_DIR="${HOME}/.config"
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
THEME_NAME="boneyard"
THEMES_DIR="${CONFIG_DIR}/omarchy/themes"
SOURCE_THEME_DIR="${SCRIPT_DIR}/${THEME_NAME}"
TARGET_THEME_PATH="${THEMES_DIR}/${THEME_NAME}"
SOURCE_CONFIG_DIR="${SCRIPT_DIR}/setup"
BIN_SOURCE="${SOURCE_CONFIG_DIR}/.local/bin"
BIN_DEST="${HOME}/.local/bin"
AUTOSTART="${CONFIG_DIR}/hypr/autostart.conf"

DRYRUN=0 NO_BACKUP=0 NO_INSTALL=0
for arg in "$@"; do
    case "$arg" in
        --dry-run)    DRYRUN=1 ;;
        --no-backup)  NO_BACKUP=1 ;;
        --no-install) NO_INSTALL=1 ;;
    esac
done

info() { printf "${GREEN}[INFO] %s${NC}\n" "$1"; }
warn() { printf "${YELLOW}[WARN] %s${NC}\n" "$1"; }
die()  { printf "${RED}[ERROR] %s${NC}\n" "$1" >&2; exit 1; }

run() { ((DRYRUN)) && echo "[SIMULATE] $*" || "$@"; }

# ----------------------- VALIDATION -----------------------
[[ -d "$SOURCE_THEME_DIR" ]]  || die "Missing theme folder"
[[ -d "$SOURCE_CONFIG_DIR" ]] || die "Missing setup folder"
(( ! NO_INSTALL )) && command -v yay >/dev/null || die "yay not found"

# ----------------------- TRACKING FILES -----------------------
(( ! NO_INSTALL )) && {
    run mkdir -p "$TARGET_THEME_PATH"
    if (( DRYRUN )); then
        echo "[SIMULATE] : > $TARGET_THEME_PATH/.backup_registry"
        echo "[SIMULATE] : > $TARGET_THEME_PATH/.installed_files"
    else
        : > "$TARGET_THEME_PATH/.backup_registry"
        : > "$TARGET_THEME_PATH/.installed_files"
    fi
}

# ----------------------- DEPENDENCIES & OMARCHY HOOK -----------------------
(( ! NO_INSTALL )) && {

    if command -v hyprpm >/dev/null; then
      info "Configuring Hyprpm plugins"

        {
            run hyprpm update 2>/dev/null
            run hyprpm add https://github.com/hyprwm/hyprland-plugins 2>/dev/null
            run hyprpm enable hyprwinwrap 2>/dev/null
        } || warn "Hyprpm returned a non-fatal error (repository may already exist)"
    fi

    info "Installing required packages"
    run yay -S --needed --noconfirm glava spicetify-cli privacy-dots vesktop mpvpaper
}

# ----------------------- COPY THEME -----------------------
run mkdir -p "$THEMES_DIR"
[[ -d "$TARGET_THEME_PATH" ]] && (( ! NO_INSTALL )) && run mv -- "$TARGET_THEME_PATH" "$TARGET_THEME_PATH.bak"
(( ! NO_INSTALL )) && run cp -r -- "$SOURCE_THEME_DIR" "$THEMES_DIR/"

# ----------------------- SAFE COPY (protect monitor configs) -----------------------
safe_copy() {
    local src="$1" dst_dir="$2"
    (( NO_INSTALL )) && { echo "[WOULD] copy $src → $dst_dir"; return; }
    run mkdir -p "$dst_dir"
    shopt -s dotglob nullglob
    for item in "$src"/*; do
        local base="$(basename "$item")"
        local target="${dst_dir}/${base}"

        [[ -d "$target.bak" ]] && [[ -e "$target" ]] && run rm -rf "$target.bak"
        [[ -e "$target" && $NO_BACKUP -eq 0 ]] && {
            run mv -- "$target" "$target.bak"
            (( ! DRYRUN )) && echo "$target" >> "$TARGET_THEME_PATH/.backup_registry"
        }

        run cp -r -- "$item" "$target"
        (( ! DRYRUN )) && echo "$target" >> "$TARGET_THEME_PATH/.installed_files"
    done
    shopt -u dotglob nullglob
}

# ----------------------- COPY CONFIGS & BINARIES -----------------------
(( ! NO_INSTALL )) && {
    for dir in "$SOURCE_CONFIG_DIR"/*/; do
        [[ -d "$dir" ]] || continue
        [[ "$(basename "$dir")" == ".local" ]] && continue
        safe_copy "$dir" "$CONFIG_DIR/$(basename "$dir")"
    done
    [[ -d "$BIN_SOURCE" ]] && safe_copy "$BIN_SOURCE" "$BIN_DEST"
    run chmod +x "$BIN_DEST"/* 2>/dev/null || true
}

# ----------------------- GLAVA AUTOSTART LINE -----------------------
GLAVA_ADDED=0
(( ! NO_INSTALL )) && {
    run mkdir -p "$(dirname "$AUTOSTART")"
    [[ -f "$AUTOSTART" ]] || run touch "$AUTOSTART"
    if ! grep -E 'glava' "$AUTOSTART" >/dev/null; then
      echo 'exec-once = uwsm-app -- glava' >> "$AUTOSTART"
      GLAVA_ADDED=1
    else
      GLAVA_ADDED=1
      warn "GLAVA already exists in autostart.conf — not adding"
    fi
}
# ----------------------- APPLY THEME VIA OMARCHY -----------------------
if (( ! NO_INSTALL )); then
    OMARCHY_BIN="$HOME/.local/share/omarchy/bin"

    # Export PATH for current install execution
    export PATH="$OMARCHY_BIN:$PATH"

    # Persist PATH so user can call omarchy-* normally
    SHELL_RC=""
    [[ -n "${ZSH_VERSION:-}" ]] && SHELL_RC="$HOME/.zshrc"
    [[ -n "${BASH_VERSION:-}" ]] && SHELL_RC="$HOME/.bashrc"

    if [[ -n "$SHELL_RC" ]]; then
        if ! grep -q 'omarchy/bin' "$SHELL_RC" 2>/dev/null; then
            echo 'export PATH="$HOME/.local/share/omarchy/bin:$PATH"' >> "$SHELL_RC"
            info "Added Omarchy bin path to $SHELL_RC"
        fi
    else
        warn "Could not detect shell RC file to persist PATH"
    fi

    # Attempt to call omarchy-theme-set if present
    THEME_SET_BIN="${OMARCHY_BIN}/omarchy-theme-set"
    if [[ -x "$THEME_SET_BIN" ]]; then
        info "Applying theme using omarchy-theme-set"
        run "$THEME_SET_BIN" "$THEME_NAME" || warn "omarchy-theme-set returned an error"
    else
        warn "omarchy-theme-set not found or not executable: $THEME_SET_BIN"
    fi

    info "Installing Omarchy theme hook"
    run bash <(curl -fsSL https://imbypass.github.io/omarchy-theme-hook/install.sh)

fi

# ----------------------- ENSURE INIT.SH EXECUTABLE -----------------------
(( ! NO_INSTALL )) && [[ -f "${TARGET_THEME_PATH}/init.sh" ]] && run chmod +x "${TARGET_THEME_PATH}/init.sh"

# ----------------------- FORCE: GLAVA, MPVPAPER, INIT.SH -----------------------
if (( ! NO_INSTALL )); then
    info "Running Boneyard custom overrides"
    if [[ -x "${TARGET_THEME_PATH}/init.sh" ]]; then
        info "Running theme init.sh"
        "${TARGET_THEME_PATH}/init.sh"
    fi
    # Kill conflicting apps
    run pkill -x mpvpaper || true
    run pkill glava || true
    sleep 1

    # Force-run GLAVA if added to autostart
    (( GLAVA_ADDED )) && {
       info "Launching GLAVA (forced)"
       uwsm-app -- glava >/dev/null 2>&1 &
    }
    # Live backgrounds override
    LIVE_BG_DIR="$CONFIG_DIR/omarchy/current/theme/backgrounds/live"
    if [[ -d "$LIVE_BG_DIR" ]] && [[ -n "$(ls -A "$LIVE_BG_DIR" 2>/dev/null)" ]]; then
      info "Launching MPVPaper live background"
      sleep 0.5
      mpvpaper -s -o "no-audio --hwdec=auto --vo=gpu --loop --profile=fast panscan=1.0" '*' "$LIVE_BG_DIR" >/dev/null 2>&1 &
    fi
fi
# ----------------------- FINAL MESSAGE -----------------------
info "Boneyard installed and active"
(( DRYRUN )) && warn "(--dry-run: simulation only)"
(( NO_INSTALL )) && warn "(--no-install: nothing executed)"
(( ! NO_INSTALL )) && info "Uninstall: ${TARGET_THEME_PATH}/uninstall.sh"

