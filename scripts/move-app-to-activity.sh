#!/usr/bin/env bash
# move-app-to-activity.sh - Move focused window to another activity

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <activity_name|activity_uuid|all>"
    echo "Note: Use 'all' or '00000000-0000-0000-0000-000000000000' to show on all activities."
    exit 1
fi

TARGET="$1"
UUID=""

if [[ "$TARGET" == "all" ]]; then
    UUID="00000000-0000-0000-0000-000000000000"
elif [[ "$TARGET" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
    UUID="$TARGET"
else
    # Look up by name
    while IFS= read -r act_id; do
        [[ -z "$act_id" ]] && continue
        act_name=$(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ActivityName "$act_id" 2>/dev/null || true)
        if [[ "$act_name" == "$TARGET" ]]; then
            UUID="$act_id"
            break
        fi
    done < <(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ListActivities 2>/dev/null || true)
fi

if [[ -z "$UUID" ]]; then
    echo "Error: Activity '$TARGET' not found." >&2
    exit 1
fi

if ! command -v xprop >/dev/null 2>&1; then
    echo "Error: xprop is required for X11 window activity management." >&2
    exit 1
fi

# Get the window ID of the focused window
WINDOW_ID=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $5}' || true)

if [[ -z "$WINDOW_ID" || "$WINDOW_ID" == "0x0" ]]; then
    MSG="No focused window found."
    echo "$MSG" >&2
    if command -v kdialog >/dev/null 2>&1; then
        kdialog --msgbox "$MSG" 2>/dev/null || true
    elif command -v whiptail >/dev/null 2>&1; then
        whiptail --msgbox "$MSG" 10 50 2>/dev/null || true
    fi
    exit 1
fi

# Set _KDE_NET_WM_ACTIVITIES atom on the window
xprop -id "$WINDOW_ID" -f _KDE_NET_WM_ACTIVITIES 8s -set _KDE_NET_WM_ACTIVITIES "$UUID"

MSG="Window $WINDOW_ID moved to activity: $TARGET ($UUID)"
echo "$MSG"
if command -v kdialog >/dev/null 2>&1; then
    kdialog --msgbox "$MSG" 2>/dev/null || true
elif command -v whiptail >/dev/null 2>&1; then
    whiptail --msgbox "$MSG" 10 60 2>/dev/null || true
fi
