# Configuration Guide

This guide explains how the patches modify your KDE configuration files and what
each change does.

## kwinrc Patch Changes

The `patches/kwinrc.patch` file modifies the following sections:

### [Desktops] section
- **Number**: Changes from `1` to `16` (4x4 grid). This determines the total number
  of virtual desktops available.
- **Rows**: Changes from `1` to `4`. Number of desktop rows in the grid.
- **Columns**: Added setting set to `4`. Number of desktop columns in the grid.

### [Plugins] section
- **activity_toolsEnabled**: Already set to `true` in most configurations. Patch
  ensures it's explicitly set.
- **virtual_desktop_toolsEnabled**: Already set to `true`. Patch ensures explicit enablement.
- **activity_toolsConfig**: New entry pointing to the activity tools configuration file.
  This tells KDE where to find the activity-to-desktop mappings.

### [SubSession: UUID] entries
Each existing SubSession entry gains a `name=` field:
- Before: `active=-1` and `count=0`
- After: `active=-1`, `count=0`, and `name=Activity_01` (or corresponding number)

This names each desktop session, making them identifiable in the activity switcher
and pager.

### [ActivityTools] section (added at end of file)
- **currentDesktop**: Points to the main/current desktop UUID (`2fdfb9a8-bbaa-46ca-b25d-15c282e2b7dd`)
- **defaultRows**: Sets the default row count for the activity tools plugin (`4`)
- **defaultColumns**: Sets the default column count for the activity tools plugin (`4`)

## activity_toolsrc Patch Changes

The `patches/activity_toolsrc.patch` file modifies:

### [currentDesktop] section
- Changes from `042ac180-8c98-4af5-8885-13739993c174=` to
  `2fdfb9a8-bbaa-46ca-b25d-15c282e2b7dd=`
- This sets the current/active desktop to match the kwinrc Id_1 entry

### [desktops] section
- All 126 UUID entries gain descriptive names:
  - `2fdfb9a8-bbaa-46ca-b25d-15c282e2b7dd=Desktop_01`
  - `042ac180-8c98-4af5-8885-13739993c174=Desktop_02`
  - `045ed1da-7a7b-47c0-91a1-d90cd90a5c58=Desktop_03`
  - ... (all the way to `ff11232c-79da-41fa-8674-e94a9f96afbe=Desktop_126`)

This provides a complete mapping of all activity UUIDs to human-readable names,
which the activity_tools plugin uses to display activity names in the UI.

## khotkeysrc Patch Changes

The `patches/khotkeysrc.patch` file adds:

- **Meta_F1 through Meta_F5** shortcuts mapped to `SetCurrentActivityByName`
  for Activity_01 through Activity_05

These provide quick keyboard navigation between the first five activities without
needing to use the activity switcher dialog.

## Applying Patches

### Recommended method
```bash
# Backup existing configs
cp ~/.config/kwinrc ~/.config/kwinrc.backup
cp ~/.config/activity_toolsrc ~/.config/activity_toolsrc.backup
cp ~/.config/khotkeysrc ~/.config/khotkeysrc.backup

# Apply patches from the repo root
cd kde-dynamic-virtual-desktop-activities
patch -p0 < patches/kwinrc.patch
patch -p0 < patches/activity_toolsrc.patch
patch -p0 < patches/khotkeysrc.patch
```

### Manual alternative
If you prefer not to use the `patch` command, you can apply the changes manually
by reviewing the diff sections and adding/modifying the corresponding lines in
your config files.

## Rolling Back

To revert changes:
```bash
cp ~/.config/kwinrc.backup ~/.config/kwinrc
cp ~/.config/activity_toolsrc.backup ~/.config/activity_toolsrc
cp ~/.config/khotkeysrc.backup ~/.config/khotkeysrc
```