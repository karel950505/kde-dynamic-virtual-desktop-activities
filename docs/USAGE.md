# Usage Guide

This guide provides detailed usage examples for all scripts in this repository.

## Creating Activities

### Basic usage
```bash
./scripts/create-activity.sh
```
- Prompts for an activity name
- Creates the activity via KDE ActivityManager D-Bus
- Sets the new activity as the current one

### With pre-defined name
```bash
./scripts/create-activity.sh <<< "Work"
```

## Deleting Activities

### Basic usage
```bash
./scripts/delete-activity.sh
```
- Displays a menu of all current activities
- Prompts to select which activity to delete
- Removes the activity and cleans up kwinrc entries

### Delete specific activity by UUID
```bash
./scripts/delete-activity.sh 2fdfb9a8-bbaa-46ca-b25d-15c282e2b7dd
```

## Listing Activities

### Basic usage
```bash
./scripts/list-activities.sh
```
Output format:
```
UUID                                   Name                    Desktop  Active
--------------------------------------------------------------------
2fdfb9a8-...                          Activity_01              1       *
042ac180-...                          Activity_02              2       
...
```

### Filter by name
```bash
./scripts/list-activities.sh | grep "Activity_01"
```

## Switching Activities

### Switch by name
```bash
./scripts/switch-activity.sh Activity_01
```

### Switch by UUID
```bash
./scripts/switch-activity.sh 2fdfb9a8-bbaa-46ca-b25d-15c282e2b7dd
```

### Switch using keyboard shortcut (after patch)
- Meta+F1 -> Activity_01
- Meta+F2 -> Activity_02
- etc.

## Desktop Grid Configuration

### Set up dynamic desktops (4x4 grid = 16 desktops)
```bash
./scripts/setup-dynamic-desktops.sh 4 4
```

### Set up different grid sizes
```bash
# 5x5 grid = 25 desktops
./scripts/setup-dynamic-desktops.sh 5 5

# 3x3 grid = 9 desktops
./scripts/setup-dynamic-desktops.sh 3 3
```

### Change desktop grid dimensions
```bash
./scripts/resize-desktops.sh 3 3
```

## Moving Windows Between Activities

### Move focused window to another activity
```bash
./scripts/move-app-to-activity.sh Activity_02
```

### Move specific window (if xprop available)
```bash
# First get window ID
xprop | grep _NET_WM_WINDOW

# Then move it
./scripts/move-app-to-activity.sh Activity_03
```

## Exporting Configuration

### Export activity config to JSON
```bash
./scripts/export-activity-config.sh
```
- Output written to `/tmp/activity-config-export.json`
- Includes kwinrc settings (Number, Rows, Columns) and activity-to-desktop mappings
- Useful for backing up or sharing your configuration

### Example exported JSON
```json
{
  "kwinrc": {
    "number": 16,
    "rows": 4,
    "cols": 4
  },
  "activities": [
    {"uuid": "2fdfb9a8-...", "name": "Activity_01"},
    {"uuid": "042ac180-...", "name": "Activity_02"},
    ...
  ],
  "desktops": [
    {"uuid": "2fdfb9a8-...", "desktop": "Desktop_01"},
    {"uuid": "042ac180-...", "desktop": "Desktop_02"},
    ...
  ]
}
```

## Installation

### Manual (step-by-step)
```bash
git clone https://github.com/karel950505/kde-dynamic-virtual-desktop-activities.git
cd kde-dynamic-virtual-desktop-activities
chmod +x scripts/*.sh
# Apply patches
patch -p0 < patches/kwinrc.patch
patch -p0 < patches/activity_toolsrc.patch
patch -p0 < patches/khotkeysrc.patch
# Run setup
./scripts/setup-dynamic-desktops.sh 4 4
```

### Automatic (recommended)
Run the included `install.sh` script to automate the entire process:

```bash
./install.sh
```

The installation script performs the following steps:
1. **Prerequisite check** - Verifies `qdbus` and `patch` are available
2. **Repository setup** - Clones (or updates) the repo to the default or custom directory
3. **Script permissions** - Makes all `scripts/*.sh` executable with `chmod +x`
4. **Configuration backup** - Backs up existing `~/.config/{kwinrc, activity_toolsrc, khotkeysrc}` to `backups/`
5. **Patch application** - Applies `kwinrc.patch`, `activity_toolsrc.patch`, and `khotkeysrc.patch`
6. **Initial configuration** - Runs `./scripts/setup-dynamic-desktops.sh 4 4` to set up a 4x4 dynamic desktop grid
7. **Completion message** - Instructs the user to log out/in or run `kwin_x11 --replace`

After installation, you can:
- Create a new activity: `./scripts/create-activity.sh`
- List all activities: `./scripts/list-activities.sh`
- Switch activities: `./scripts/switch-activity.sh Activity_01`
- Configure the desktop grid: `./scripts/setup-dynamic-desktops.sh 5 5`
- Export your config: `./scripts/export-activity-config.sh`