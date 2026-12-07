#!/usr/bin/env bash
# list-activities.sh - List all KDE Activities with their names and current status

set -euo pipefail

echo "=== KDE Activities ==="
echo ""
printf "%-38s %-25s %s\n" "UUID" "Name" "Status"
echo "--------------------------------------------------------------------------------"

CURRENT_ACT=$(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.CurrentActivity 2>/dev/null || echo "")

mapfile -t ACTIVITIES < <(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ListActivities 2>/dev/null || true)

if [[ ${#ACTIVITIES[@]} -eq 0 ]]; then
    echo "No activities found."
    exit 0
fi

for uuid in "${ACTIVITIES[@]}"; do
    [[ -z "$uuid" ]] && continue
    name=$(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ActivityName "$uuid" 2>/dev/null || true)
    if [[ -z "$name" ]]; then
        name="(unnamed)"
    fi

    status="-"
    if [[ "$uuid" == "$CURRENT_ACT" ]]; then
        status="* (active)"
    fi

    printf "%-38s %-25s %s\n" "$uuid" "${name:0:24}" "$status"
done
