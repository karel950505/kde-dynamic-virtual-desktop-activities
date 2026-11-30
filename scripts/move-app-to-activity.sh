#!/usr/bin/env bash
# move-app-to-activity.sh - Move focused window to another activity

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <activity_name|activity_uuid>"
    exit 1
fi

TARGET="$1"

# Get the window ID of the focused window
WINDOW_ID=$(xprop -root _NET_ACTIVE_WINDOW | awk '{print $5}')

if [[ -z "$WINDOW_ID" ]]; then
    kdialog --msgbox "No focused window found." 2>/dev/null || whiptail --msgbox "No focused window found." 0 0
    exit 1
fi

# Try to move by name first, then by UUID
qdbus org.kde.KWin /KWin org.kde.KWin.MoveWindowToActivity "$WINDOW_ID" "$TARGET" > /dev/null 2>&1

if [[ $? -ne 0 ]]; then
    qdbus org.kde.KWin /KWin org.kde.KWin.MoveWindowToActivityByUuid "$WINDOW_ID" "$TARGET" > /dev/null 2>&1
fi

kdialog --msgbox "Window moved to activity: $TARGET" 2>/dev/null || whiptail --msgbox "Window moved to activity: $TARGET" 0 0