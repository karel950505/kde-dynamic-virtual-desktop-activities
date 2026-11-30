#!/usr/bin/env bash
# list-activities.sh - List all KDE Activities with their desktop assignments

set -euo pipefail

echo "=== KDE Activities ==="
echo ""

# Header
echo "UUID                                   Name                    Desktop  Active"
echo "--------------------------------------------------------------------"

# Get activities from ActivityManager
ACTIVITIES=$(qdbus org.kde.ActivityManager /org/kde/ActivityManager org.kde.ActivityManager.ListActivities 2>/dev/null || echo "")

if [[ -z "$ACTIVITIES" ]]; then
    echo "No activities found."
    exit 0
fi

# Parse each activity
while IFS= read -r line; do
    UUID=$(echo "$line" | awk '{print $1}')
    NAME=$(echo "$line" | sed 's/^[^ ]* //')

    # Get desktop assignment from kwinrc
    DESKTOP=""
    ACTIVE="-"

    if grep -q "\[Desktop $UUID\]" ~/.config/kwinrc 2>/dev/null; then
        DESKTOP=$(grep -A10 "\[Desktop $UUID\]" ~/.config/kwinrc 2>/dev/null | grep "^Rows" | head -1 | sed 's/.*= //')
        if [[ -z "$DESKTOP" ]]; then
            DESKTOP=$(grep -A20 "\[Desktop $UUID\]" ~/.config/kwinrc 2>/dev/null | grep "^Count" | head -1 | sed 's/.*= //')
        fi
        # Also check if it's the active desktop
        if grep -q "active=1" ~/.config/kwinrc 2>/dev/null | grep -A5 "\[Desktop $UUID\]"; then
            ACTIVE="*"
        fi
    fi

    # Truncate if too long
    UUID_SHORT="${UUID:0:36}..."
    NAME_SHORT="${NAME:0:20}..."

    printf "%-38s %-21s %-8s %s\n" "$UUID_SHORT" "$NAME_SHORT" "$DESKTOP" "$ACTIVE"
done <<< "$ACTIVITIES"