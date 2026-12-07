#!/usr/bin/env bash
# delete-activity.sh - Delete a KDE Activity with prompt or argument

set -euo pipefail

TARGET="${1:-}"

# Collect activities: array of UUIDs and Names
mapfile -t ACT_LIST < <(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ListActivities 2>/dev/null || true)

if [[ ${#ACT_LIST[@]} -eq 0 ]]; then
    echo "No activities found."
    exit 1
fi

UUID=""

if [[ -n "$TARGET" ]]; then
    if [[ "$TARGET" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
        UUID="$TARGET"
    else
        for id in "${ACT_LIST[@]}"; do
            name=$(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ActivityName "$id" 2>/dev/null || true)
            if [[ "$name" == "$TARGET" ]]; then
                UUID="$id"
                break
            fi
        done
    fi
fi

if [[ -z "$UUID" ]]; then
    # Interactive selection
    MENU_ITEMS=()
    KDIALOG_ITEMS=()
    for id in "${ACT_LIST[@]}"; do
        name=$(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ActivityName "$id" 2>/dev/null || true)
        label="${name:-Unnamed} ($id)"
        KDIALOG_ITEMS+=("$id" "$label")
        MENU_ITEMS+=("$id" "${label:0:40}")
    done

    if command -v kdialog >/dev/null 2>&1; then
        UUID=$(kdialog --radiolist "Select activity to delete:" "${KDIALOG_ITEMS[@]}" 2>/dev/null || true)
    elif command -v whiptail >/dev/null 2>&1; then
        UUID=$(whiptail --menu "Select activity to delete:" 15 70 6 "${MENU_ITEMS[@]}" 3>&1 1>&2 2>&1 || true)
    else
        echo "Available activities:"
        select opt in "${ACT_LIST[@]}"; do
            UUID="$opt"
            break
        done
    fi
fi

if [[ -z "$UUID" ]]; then
    echo "No activity selected. Cancelled."
    exit 0
fi

# Remove the activity
qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.RemoveActivity "$UUID" > /dev/null 2>&1 || true

# Cleanup kwinrc entry if exists
KWINRC="$HOME/.config/kwinrc"
if [[ -f "$KWINRC" ]]; then
    sed -i "/\[SubSession: $UUID\]/,/^\[/d" "$KWINRC" 2>/dev/null || true
    sed -i "/\[Desktop $UUID\]/,/^\[/d" "$KWINRC" 2>/dev/null || true
fi

MSG="Activity '$UUID' deleted successfully."
echo "$MSG"
if command -v kdialog >/dev/null 2>&1; then
    kdialog --msgbox "$MSG" 2>/dev/null || true
elif command -v whiptail >/dev/null 2>&1; then
    whiptail --msgbox "$MSG" 10 60 2>/dev/null || true
fi
