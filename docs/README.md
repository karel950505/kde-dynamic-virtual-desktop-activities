# KDE Dynamic Virtual Desktop & Activities

A comprehensive collection of scripts, patches, and documentation for managing dynamic virtual desktops and activities in KDE Plasma.

## Overview

This repository provides tools to:
- Create, delete, list, and switch between KDE Activities
- Configure dynamic virtual desktop grids (rows/columns)
- Manage activity-to-desktop mappings
- Keyboard shortcuts for quick activity navigation

## Prerequisites

- KDE Plasma 5 or 6
- `qdbus` for D-Bus communication with KDE services
- `kdialog` or `whiptail` for prompts
- `xprop` for window management

## Installation

### Manual (step-by-step)
1. Clone this repository:
   ```bash
   git clone https://github.com/karel950505/kde-dynamic-virtual-desktop-activities.git
   cd kde-dynamic-virtual-desktop-activities
   ```

2. Make scripts executable:
   ```bash
   chmod +x scripts/*.sh
   ```

3. Apply patches to your KDE configuration:
   ```bash
   # Apply kwinrc patch
   patch -p0 < patches/kwinrc.patch

   # Apply activity_toolsrc patch
   patch -p0 < patches/activity_toolsrc.patch

   # Apply khotkeysrc patch
   patch -p0 < patches/khotkeysrc.patch
   ```

4. Run the setup script to configure dynamic desktops:
   ```bash
   ./scripts/setup-dynamic-desktops.sh [rows] [columns]
   ```

   Default: `./scripts/setup-dynamic-desktops.sh 4 4` (16 desktops in 4x4 grid)

### Automatic (recommended)
Run the included `install.sh` script to automate the entire process:
```bash
# Option A: Run with default repo location
./install.sh

# Option B: Specify a custom directory
KDE_DYNAMIC_VD_DIR=$HOME/my-kde-config ./install.sh
```

The installation script will:
- Clone (or update) the repository
- Make all scripts executable
- Back up your existing KDE configurations (`kwinrc`, `activity_toolsrc`, `khotkeysrc`)
- Apply all three patches (`kwinrc.patch`, `activity_toolsrc.patch`, `khotkeysrc.patch`)
- Run `setup-dynamic-desktops.sh 4 4` to configure a 4x4 desktop grid
- Provide setup completion instructions

After installation, log out and log back in, or run `kwin_x11 --replace` to apply changes.

## Quick Start

### Create a new activity:
```bash
./scripts/create-activity.sh
```

### List all activities:
```bash
./scripts/list-activities.sh
```

### Switch to an activity:
```bash
./scripts/switch-activity.sh Activity_01
# Or by UUID:
./scripts/switch-activity.sh 2fdfb9a8-bbaa-46ca-b25d-15c282e2b7dd
```

### Move current window to another activity:
```bash
./scripts/move-app-to-activity.sh Activity_02
```

### Configure desktop grid:
```bash
./scripts/setup-dynamic-desktops.sh 5 5  # 25 desktops in 5x5 grid
./scripts/resize-desktops.sh 3 3       # Change to 3x3 grid
```

### Export activity configuration:
```bash
./scripts/export-activity-config.sh
# Exports to /tmp/activity-config-export.json
```

## Configuration

### Patches

- **patches/kwinrc.patch** - Updates desktop grid size (Rows/Columns), enables `activity_tools` and `virtual_desktop_tools` plugins, adds `activity_toolsConfig` reference, and adds `name` fields to SubSession entries with activity names. Also adds `[ActivityTools]` section with currentDesktop and default grid settings.

- **patches/activity_toolsrc.patch** - Updates `[currentDesktop]` to point to the main desktop, and populates `[desktops]` with all 126 UUIDs mapped to Desktop_01 through Desktop_126 names.

- **patches/khotkeysrc.patch** - Adds Meta+F1 through Meta+F5 keyboard shortcuts for quick activity switching.

### Manual Configuration

If you prefer not to use patches, you can manually adjust:
- `~/.config/kwinrc` - Desktop grid settings and plugin configuration
- `~/.config/activity_toolsrc` - Current desktop and desktop mappings
- `~/.config/khotkeysrc` - Keyboard shortcuts for activity navigation

## Scripts Reference

| Script | Description |
|--------|-------------|
| `create-activity.sh` | Prompt for activity name, create via D-Bus, set as current |
| `delete-activity.sh` | List activities, prompt for selection, remove activity |
| `list-activities.sh` | Display all activities with UUID, name, desktop, active status |
| `switch-activity.sh` | Switch between activities by name or UUID |
| `setup-dynamic-desktops.sh` | Configure Rows/Columns, enable plugins, restart kwin |
| `resize-desktops.sh` | Change desktop grid dimensions |
| `move-app-to-activity.sh` | Move focused window to specified activity |
| `export-activity-config.sh` | Export activity config to JSON for backup |

## Troubleshooting

- If kwin doesn't restart after running setup scripts, try: `kwin_x11 --replace`
- If activities don't appear, ensure `activity_tools` plugin is enabled in System Settings > Window Management > Activity Switcher
- If D-Bus commands fail, verify KDE services are running: `systemctl --user status org.kde.ActivityManager`
- For patch conflicts, backup your config files before applying: `cp ~/.config/kwinrc ~/.config/kwinrc.backup`

## License

MIT - Feel free to use and modify these scripts and patches for your KDE setup.