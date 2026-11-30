#!/usr/bin/env bash
# resize-desktops.sh - Change desktop grid dimensions (Rows/Columns) in kwinrc

set -euo pipefail

KWINRC="$HOME/.config/kwinrc"

if [[ ! -f "$KWINRC" ]]; then
    echo "Error: $KWINRC not found"
    exit 1
fi

if [[ $# -lt 2 ]]; then
    echo "Usage: $0 <rows> <columns>"
    exit 1
fi

ROWS="$1"
COLS="$2"

# Update kwinrc
sed -i "s/^Rows=.*/Rows=$ROWS/" "$KWINRC"
sed -i "s/^Columns=.*/Columns=$COLS/" "$KWINRC"

# Restart kwin
qdbus org.kde.KWin /KWin restart > /dev/null 2>&1 || kwin_x11 --replace > /dev/null 2>&1

kdialog --msgbox "Desktop grid updated: $ROWS rows x $COLS columns" 2>/dev/null || \
    whiptail --msgbox "Desktop grid updated: $ROWS rows x $COLS columns" 0 0