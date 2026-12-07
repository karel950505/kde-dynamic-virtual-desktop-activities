#!/usr/bin/env bash
# switch-activity.sh - Switch between KDE Activities by name or UUID

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <activity_name|activity_uuid>"
    exit 1
fi

TARGET="$1"
UUID=""

# Check if TARGET is already a UUID format (8-4-4-4-12 hex characters)
if [[ "$TARGET" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
    UUID="$TARGET"
else
    # Look up UUID by activity name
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

if qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.SetCurrentActivity "$UUID" > /dev/null 2>&1; then
    MSG="Switched to activity: $TARGET ($UUID)"
    echo "$MSG"
    if command -v kdialog >/dev/null 2>&1; then
        kdialog --msgbox "$MSG" 2>/dev/null || true
    elif command -v whiptail >/dev/null 2>&1; then
        whiptail --msgbox "$MSG" 10 60 2>/dev/null || true
    fi
else
    echo "Error: Failed to switch to activity '$TARGET' ($UUID)." >&2
    exit 1
fi
