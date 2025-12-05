# 💀 Boneyard Hyprland Theme Installer 💀

## Overview

This is the official installer for the **Boneyard** theme, designed for Arch Linux systems utilizing the **Hyprland** Wayland compositor and the **Omarchy** theme infrastructure.

The script automates the installation process, securely applies configurations with full backup support, manages dependencies via `yay`, and generates a fully reversible uninstall script.

---

## 🚀 Quick Installation

To install the theme and all dependencies (requires `yay` to be installed):

# 1. Navigate to the directory containing this README and install.sh

cd /path/to/your/theme/

# 2. Make the installer executable

chmod +x install.sh

# 3. Execute the full installation

./install.sh

## 🛠️ Features and Dependencies

The installer ensures your environment is configured correctly:

### Requirements

| Software               | Function                                |
| :--------------------- | :-------------------------------------- |
| **Hyprland**           | Wayland Compositor                      |
| **Omarchy Theme Hook** | Theme management system                 |
| **yay**                | AUR Helper (Mandatory for dependencies) |

### Dependencies Installed (via `yay`)

The following packages are checked for and installed/updated:

- `glava` (Audio Visualizer)
- `spicetify-cli` (Spotify customization)
- `privacy-dots` (System utility)
- `vesktop` (Custom Discord client)

### Safety and Backup

The script prevents loss of your existing configurations:

- **Secure Merge:** Theme configurations (e.g., `setup/hypr/`) are safely **merged** with your active configuration directories (`~/.config/hypr/`).
- **Full Backup:** Any file that is overwritten (e.g., `hyprland.conf`) is automatically moved to a backup (`.bak`) and tracked in a registry file.

## 🛠️ Features and Dependencies

The installer ensures your environment is configured correctly:

### Requirements

| Software               | Function                                |
| :--------------------- | :-------------------------------------- |
| **Hyprland**           | Wayland Compositor                      |
| **Omarchy Theme Hook** | Theme management system                 |
| **yay**                | AUR Helper (Mandatory for dependencies) |

### Dependencies Installed (via `yay`)

The following packages are checked for and installed/updated:

- `glava` (Audio Visualizer)
- `spicetify-cli` (Spotify customization)
- `privacy-dots` (System utility)
- `vesktop` (Custom Discord client)

### Safety and Backup

The script prevents loss of your existing configurations:

- **Secure Merge:** Theme configurations (e.g., `setup/hypr/`) are safely **merged** with your active configuration directories (`~/.config/hypr/`).
- **Full Backup:** Any file that is overwritten (e.g., `hyprland.conf`) is automatically moved to a backup (`.bak`) and tracked in a registry file.

## 🗑️ Uninstallation

To completely remove the **Boneyard** theme and restore your original backed-up configurations:

1.  Run the generated uninstall script:

```bash
~/.config/omarchy/themes/boneyard/uninstall.sh

The script performs a clean reversal:

Restores all files saved in backup (*.bak).

Removes all files that were installed by the theme.

Removes the theme directory.

```
