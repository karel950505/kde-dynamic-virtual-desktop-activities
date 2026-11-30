#!/usr/bin/env bash
# switch-activity.sh - Switch between KDE Activities

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <activity_name|activity_uuid>"
    exit 1
fi

TARGET="$1"

# Try to switch by name first, then by UUID
qdbus org.kde.ActivityManager /org/kde/ActivityManager org.kde.ActivityManager.SetCurrentActivityByName "$TARGET" > /dev/null 2>&1

if [[ $? -ne 0 ]]; then
    # Try by UUID
    qdbus org.kde.ActivityManager /org/kde/ActivityManager org.kde.ActivityManager.SetCurrentActivityByUuid "$TARGET" > /dev/null 2>&1
fi

kdialog --msgbox "Switched to activity: $TARGET" 2>/dev/null || whiptail --msgbox "Switched to activity: $TARGET" 0 0