# Troubleshooting

Common issues and solutions when using this KDE dynamic virtual desktop & activities setup.

## kwin Won't Restart After Running setup-dynamic-desktops.sh

### Symptoms
- Script completes but desktop grid doesn't update
- Error message about failed to connect to D-Bus

### Solutions
1. **Manual restart**: After running the script, manually restart kwin:
   ```bash
   kwin_x11 --replace
   ```
   Or using D-Bus:
   ```bash
   qdbus org.kde.KWin /KWin restart
   ```

2. **Check D-Bus session**: Ensure your KDE session is properly running:
   ```bash
   echo $DBUS_SESSION_BUS_ADDRESS
   ```

3. **Fallback**: If D-Bus fails, the scripts will still modify kwinrc manually. You
   can then log out and log back in, or restart plasma-shell:
   ```bash
   qdbus org.kde.plasmashell /PlasmaShell restart
   ```

## Activities Not Appearing in Switcher

### Symptoms
- Newly created activities don't show in the activity switcher (Super+Tab or
  the dedicated activity pager)
- The activity_tools plugin seems not to be loading

### Solutions
1. **Enable activity_tools plugin**: Go to System Settings > Window Management >
   Activity Switcher and ensure "Enable Activity Tools" is checked.

2. **Verify activity_toolsConfig path**: The patch sets
   `activity_toolsConfig=/home/karel/.config/activity_toolsrc`. Ensure this file
   exists and has the correct `[desktops]` section.

3. **Restart plasma**: After adding names to SubSession entries, restart:
   ```bash
   qdbus org.kde.KWin /KWin restart
   ```

4. **Check kwinrc plugins line**: Verify these lines exist and are uncommented:
   ```
   activity_toolsEnabled=true
   virtual_desktop_toolsEnabled=true
   ```

## Patch Application Failures

### Symptoms
- `patch` command reports "FAILED" or "hundreds of hunks rejected"
- Configuration files look unchanged after applying patches

### Solutions
1. **Create backups first**: Always backup before applying patches (see Configuration guide).

2. **Check file compatibility**: The patches are generated against the current
   kwinrc and activity_toolsrc found in `~/.config/`. If you've made significant
   manual changes to these files, the patch may not apply cleanly.

3. **Apply manually**: If patch fails, you can manually apply the changes:
   - For kwinrc: Update Number, Rows, Columns, add activity_toolsConfig, add name
     fields to SubSession entries, add [ActivityTools] section
   - For activity_toolsrc: Update [currentDesktop] and add names to all [desktops] entries

4. **Use --reverse flag**: If you need to revert a patch:
   ```bash
   patch -p0 --reverse < patches/kwinrc.patch
   ```

## UUID Mismatches

### Symptoms
- Activities create but don't map to the correct desktop
- list-activities.sh shows incorrect desktop assignments
- Windows move to wrong activities

### Solutions
1. **Verify UUID consistency**: The `currentDesktop` in activity_toolsrc must match
   the `Id_1` entry in kwinrc. Both should be `2fdfb9a8-bbaa-46ca-b25d-15c282e2b7dd`
   (or whichever UUID you use as your main desktop).

2. **Re-apply patches**: If UUIDs get out of sync, re-applying the patches will
   restore consistency.

3. **Check SubSession numbering**: Ensure SubSession entries in kwinrc correspond
   to the correct UUIDs in activity_toolsrc. The patches map them in order.

## Export Import Issues

### Symptoms
- Exported JSON file doesn't contain expected data
- Importing exported config causes errors

### Solutions
1. **Check jq availability**: The export script requires `jq` to be installed:
   ```bash
   jq --version
   ```
   If not installed: `sudo apt install jq` or `sudo dnf install jq`

2. **Verify file paths**: The export script reads from `$HOME/.config/kwinrc`
   and `$HOME/.config/activity_toolsrc`. Ensure these paths are correct.

3. **JSON format**: The exported file is valid JSON. Use `jq .` to validate:
   ```bash
   jq . /tmp/activity-config-export.json
   ```

## Keyboard Shortcuts Not Working

### Symptoms
- Meta+F1 through Meta+F5 don't switch activities
- Shortcuts conflict with other KDE shortcuts

### Solutions
1. **Check khotkeysrc**: Verify the shortcuts were added:
   ```bash
   grep -A2 "ModifierOnlyShortcuts\|Meta_F" ~/.config/khotkeysrc
   ```

2. **No conflict**: Ensure Meta+F1-F5 aren't already assigned to other actions.
   You can change the modifiers in khotkeysrc if needed.

3. **Restart shortcuts**: After modifying khotkeysrc, restart KDE shortcuts:
   ```bash
   qdbus org.kde.KWin /KWin restart
   ```

## Need More Help?

- Check the [KDE Plasma documentation](https://community.kde.org/Plasma)
- Search for specific error messages in the KDE bug tracker
- Join the #kde channel on Libera.Chat IRC network