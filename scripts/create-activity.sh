#!/usr/bin/env bash
# create-activity.sh - Create a new KDE Activity with a prompt for the name

set -euo pipefail

NAME="${1:-}"

if [[ -z "$NAME" ]]; then
    if command -v kdialog >/dev/null 2>&1; then
        NAME=$(kdialog --inputbox "Enter activity name:" "MyActivity" 2>/dev/null || true)
    elif command -v whiptail >/dev/null 2>&1; then
        NAME=$(whiptail --inputbox "Enter activity name:" 10 50 "MyActivity" 3>&1 1>&2 2>&1 || true)
    else
        read -r -p "Enter activity name: " NAME
    fi
fi

if [[ -z "$NAME" ]]; then
    echo "No activity name provided. Aborted."
    exit 1
fi

UUID=$(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.AddActivity "$NAME" 2>/dev/null)

if [[ -z "$UUID" ]]; then
    echo "Error: Failed to create activity '$NAME' via D-Bus." >&2
    exit 1
fi

# Set as current activity
qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.SetCurrentActivity "$UUID" > /dev/null 2>&1 || true

MSG="Activity '$NAME' ($UUID) created and set as current."
echo "$MSG"
if command -v kdialog >/dev/null 2>&1; then
    kdialog --msgbox "$MSG" 2>/dev/null || true
elif command -v whiptail >/dev/null 2>&1; then
    whiptail --msgbox "$MSG" 10 60 2>/dev/null || true
fi
