#!/usr/bin/env bash
# setup-dynamic-desktops.sh - Configure dynamic virtual desktops and activities in KWin

set -euo pipefail

KWINRC="$HOME/.config/kwinrc"

if [[ ! -f "$KWINRC" ]]; then
    echo "Error: $KWINRC not found"
    exit 1
fi

# Default configuration: 4 rows, 4 columns = 16 desktops
ROWS=${1:-4}
COLS=${2:-4}

# Update or add [Desktops] section
if grep -q "\[Desktops\]" "$KWINRC"; then
    sed -i "s/^Number=.*/Number=$((ROWS * COLS))/" "$KWINRC"
else
    echo "" >> "$KWINRC"
    echo "[Desktops]" >> "$KWINRC"
    echo "Number=$((ROWS * COLS))" >> "$KWINRC"
fi

# Update Rows and Columns
sed -i "s/^Rows=.*/Rows=$ROWS/" "$KWINRC"
sed -i "s/^Columns=.*/Columns=$COLS/" "$KWINRC"

# Enable activity_tools and virtual_desktop_tools plugins
sed -i 's/^activity_toolsEnabled=.*/activity_toolsEnabled=true/' "$KWINRC" || \
    echo "activity_toolsEnabled=true" >> "$KWINRC"

sed -i 's/^virtual_desktop_toolsEnabled=.*/virtual_desktop_toolsEnabled=true/' "$KWINRC" || \
    echo "virtual_desktop_toolsEnabled=true" >> "$KWINRC"

# Restart kwin to apply changes
qdbus org.kde.KWin /KWin restart > /dev/null 2>&1 || kwin_x11 --replace > /dev/null 2>&1

kdialog --msgbox "Dynamic desktops configured: $ROWS rows x $COLS columns ($((ROWS * COLS)) desktops). Plugins enabled.\n\nChanges applied to $KWINRC" 2>/dev/null || \
    whiptail --msgbox "Dynamic desktops configured: $ROWS rows x $COLS columns ($((ROWS * COLS)) desktops). Plugins enabled." 0 0