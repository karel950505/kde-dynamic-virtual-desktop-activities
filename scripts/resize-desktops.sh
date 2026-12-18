#!/usr/bin/env bash
# resize-desktops.sh - Change desktop grid dimensions (Rows/Columns) in kwinrc safely

set -euo pipefail

KWINRC="${KWINRC:-$HOME/.config/kwinrc}"

if [[ $# -lt 2 ]]; then
    echo "Usage: $0 <rows> <columns>"
    exit 1
fi

ROWS="$1"
COLS="$2"
TOTAL=$((ROWS * COLS))

write_kwin_key() {
    local group="$1"
    local key="$2"
    local val="$3"

    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file "$KWINRC" --group "$group" --key "$key" "$val"
    elif command -v kwriteconfig5 >/dev/null 2>&1; then
        kwriteconfig5 --file "$KWINRC" --group "$group" --key "$key" "$val"
    else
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

write_kwin_key "Desktops" "Number" "$TOTAL"
write_kwin_key "Desktops" "Rows" "$ROWS"
write_kwin_key "Desktops" "Columns" "$COLS"

# Notify KWin of configuration update
if command -v qdbus >/dev/null 2>&1; then
    qdbus org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
    qdbus org.kde.KWin /KWin org.kde.KWin.reloadConfig >/dev/null 2>&1 || true
fi

MSG="Desktop grid updated: $ROWS rows x $COLS columns (Total: $TOTAL desktops)"
echo "$MSG"

if command -v kdialog >/dev/null 2>&1; then
    kdialog --msgbox "$MSG" 2>/dev/null || true
elif command -v whiptail >/dev/null 2>&1; then
    whiptail --msgbox "$MSG" 10 60 2>/dev/null || true
fi
