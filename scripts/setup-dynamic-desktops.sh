#!/usr/bin/env bash
# setup-dynamic-desktops.sh - Configure dynamic virtual desktops and activities in KWin

set -euo pipefail

KWINRC="${KWINRC:-$HOME/.config/kwinrc}"

# Default configuration: 4 rows, 4 columns = 16 desktops
ROWS=${1:-4}
COLS=${2:-4}
TOTAL=$((ROWS * COLS))

# Helper to write config safely
write_kwin_key() {
    local group="$1"
    local key="$2"
    local val="$3"

    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file "$KWINRC" --group "$group" --key "$key" "$val"
    elif command -v kwriteconfig5 >/dev/null 2>&1; then
        kwriteconfig5 --file "$KWINRC" --group "$group" --key "$key" "$val"
    else
        # Fallback simple ini setting
        mkdir -p "$(dirname "$KWINRC")"
        touch "$KWINRC"
        if ! grep -q "^\[$group\]" "$KWINRC"; then
            echo -e "\n[$group]" >> "$KWINRC"
        fi
        sed -i "/^\[$group\]/,/^\[/{s/^$key=.*/$key=$val/}" "$KWINRC" || true
        if ! grep -q "^$key=" < <(grep -A10 "^\[$group\]" "$KWINRC"); then
            sed -i "/^\[$group\]/a $key=$val" "$KWINRC"
        fi
    fi
}

echo "Configuring KWin virtual desktops: $ROWS rows x $COLS columns (Total: $TOTAL desktops)..."

write_kwin_key "Desktops" "Number" "$TOTAL"
write_kwin_key "Desktops" "Rows" "$ROWS"
write_kwin_key "Desktops" "Columns" "$COLS"

write_kwin_key "Plugins" "activity_toolsEnabled" "true"
write_kwin_key "Plugins" "virtual_desktop_toolsEnabled" "true"

# Reload or reconfigure KWin
if command -v qdbus >/dev/null 2>&1; then
    qdbus org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
    qdbus org.kde.KWin /KWin org.kde.KWin.reloadConfig >/dev/null 2>&1 || true
fi

MSG="Dynamic desktops configured: $ROWS rows x $COLS columns ($TOTAL desktops).\nPlugins enabled in $KWINRC"
echo -e "$MSG"

if command -v kdialog >/dev/null 2>&1; then
    kdialog --msgbox "$MSG" 2>/dev/null || true
elif command -v whiptail >/dev/null 2>&1; then
    whiptail --msgbox "$MSG" 10 60 2>/dev/null || true
fi
