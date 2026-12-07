# kde-dynamic-virtual-desktop-activities

A comprehensive collection of scripts, patches, and documentation for managing
dynamic virtual desktops and activities in KDE Plasma.

## Features

- **Activity Management**: Create, delete, list, and switch between KDE Activities
- **Dynamic Desktop Grids**: Configure custom rows/columns for virtual desktops
- **Activity-to-Desktop Mapping**: Map activities to specific desktops using
  activity_tools configuration
- **Keyboard Shortcuts**: Quick navigation between activities via Meta+F1-F5
- **Configuration Export/Backup**: Export full activity config to JSON

## Repository Structure

```
kde-dynamic-virtual-desktop-activities/
├── scripts/           # Utility scripts for activity and desktop management
├── patches/           # Patches for KDE configuration files (kwinrc, activity_toolsrc, khotkeysrc)
├── docs/              # Documentation (README, USAGE, CONFIGURATION, TROUBLESHOOTING)
├── .gitignore         # Git ignore rules
├── LICENSE            # License (MIT)
└── README.md          # This file
```

## Scripts

| Script | Description |
|--------|-------------|
| `create-activity.sh` | Prompt for name, create activity via D-Bus, set as current |
| `delete-activity.sh` | List activities, prompt for deletion, cleanup kwinrc |
| `list-activities.sh` | Display all activities with UUID, name, desktop, active status |
| `switch-activity.sh` | Switch between activities by name or UUID |
| `setup-dynamic-desktops.sh` | Configure Rows/Columns, enable plugins, restart kwin |
| `resize-desktops.sh` | Change desktop grid dimensions |
| `move-app-to-activity.sh` | Move focused window to another activity |
| `export-activity-config.sh` | Export activity config to JSON |

## Patches

| Patch | Target | Description |
|-------|--------|-------------|
| `kwinrc.patch` | `~/.config/kwinrc` | Updates desktop grid (Rows/Columns), enables plugins, adds activity_toolsConfig, names SubSessions, adds [ActivityTools] section |
| `activity_toolsrc.patch` | `~/.config/activity_toolsrc` | Updates currentDesktop UUID, adds names to all desktop entries |
| `khotkeysrc.patch` | `~/.config/khotkeysrc` | Adds Meta+F1-F5 shortcuts for activity switching |

## Documentation

- `docs/README.md` - Overview and quick start
- `docs/USAGE.md` - Detailed script usage with examples
- `docs/CONFIGURATION.md` - How patches modify configs, manual adjustment notes
- `docs/TROUBLESHOOTING.md` - Common issues and fixes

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

The installation script will:
- Clone (or update) the repository
- Make all scripts executable
- Back up your existing KDE configurations (`kwinrc`, `activity_toolsrc`, `khotkeysrc`)
- Apply all three patches (`kwinrc.patch`, `activity_toolsrc.patch`, `khotkeysrc.patch`)
- Run `setup-dynamic-desktops.sh 4 4` to configure a 4x4 desktop grid
- Provide setup completion instructions

After installation, log out and log back in, or run `kwin_x11 --replace` to apply changes.

## License

MIT - See LICENSE file for details.