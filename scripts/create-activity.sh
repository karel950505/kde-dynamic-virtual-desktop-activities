#!/usr/bin/env bash
# create-activity.sh - Create a new KDE Activity with a prompt for the name

set -euo pipefail

NAME=$(kdialog --inputbox "Enter activity name:" 2>/dev/null || whiptail --inputbox "Enter activity name:" 0 0 "MyActivity" 3>&1 1>&2 2>&1)

if [[ -z "$NAME" ]]; then
    exit 1
fi

qdbus org.kde.ActivityManager /org/kde/ActivityManager org.kde.ActivityManager.AddActivity "$NAME" > /dev/null

# Set as current activity
qdbus org.kde.ActivityManager /org/kde/ActivityManager org.kde.ActivityManager.SetCurrentActivityByName "$NAME" > /dev/null

kdialog --msgbox "Activity '$NAME' created and set as current." 2>/dev/null || whiptail --msgbox "Activity '$NAME' created and set as current." 0 0