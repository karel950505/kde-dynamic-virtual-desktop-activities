#!/usr/bin/env bash
# delete-activity.sh - Delete a KDE Activity with prompt for selection

set -euo pipefail

ACTIVITIES=$(qdbus org.kde.ActivityManager /org/kde/ActivityManager org.kde.ActivityManager.ListActivities 2>/dev/null)

if [[ -z "$ACTIVITIES" ]]; then
    whiptail --msgbox "No activities found." 0 0
    exit 1
fi

CHOICE=$(echo "$ACTIVITIES" | kdialog --combobox "Select activity to delete:" 2>/dev/null || whiptail --menu "Select activity to delete:" 0 0 0 $(echo "$ACTIVITIES" | while read -r id name; do echo "$id $name"; done) 3>&1 1>&2 2>&1)

if [[ -z "$CHOICE" ]]; then
    exit 1
fi

UUID=$(echo "$CHOICE" | awk '{print $1}')

# Remove the activity
qdbus org.kde.ActivityManager /org/kde/ActivityManager org.kde.ActivityManager.RemoveActivity "$UUID" > /dev/null

# Cleanup kwinrc entry for this activity's desktop
DESKTOP_ID=$(grep -A5 "\[Desktop $UUID\]" ~/.config/kwinrc 2>/dev/null | grep "^Desktop" | head -1 | sed 's/.*= //')

if [[ -n "$DESKTOP_ID" ]]; then
    # Remove the desktop subsection
    sed -i "/\[Desktop $UUID\]/,/^\[/d" ~/.config/kwinrc 2>/dev/null
fi

kdialog --msgbox "Activity '$UUID' deleted." 2>/dev/null || whiptail --msgbox "Activity '$UUID' deleted." 0 0