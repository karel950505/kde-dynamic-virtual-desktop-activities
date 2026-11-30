#!/usr/bin/env bash
# export-activity-config.sh - Export activity and desktop configuration to JSON

set -euo pipefail

KWINRC="$HOME/.config/kwinrc"
ACTIVITY_TOOLSRC="$HOME/.config/activity_toolsrc"

cat > /tmp/activity-config-export.json << 'EXPORT_EOF'
{
  "kwinrc": {},
  "activities": [],
  "desktops": []
}
EXPORT_EOF

# Parse kwinrc desktops section
if [[ -f "$KWINRC" ]] && grep -q "\[Desktops\]" "$KWINRC"; then
    # Extract Number, Rows, Columns
    NUMBER=$(grep "^Number=" "$KWINRC" | cut -d= -f2)
    ROWS=$(grep "^Rows=" "$KWINRC" | cut -d= -f2)
    COLS=$(grep "^Columns=" "$KWINRC" | cut -d= -f2)

    jq -n \
        --arg number "$NUMBER" \
        --arg rows "$ROWS" \
        --arg cols "$COLS" \
        '.kwinrc.number = ($number | tonumber)' \
        '.kwinrc.rows = ($rows | tonumber)' \
        '.kwinrc.cols = ($cols | tonumber)' >> /tmp/activity-config-export.json
fi

# Parse activities from activity_toolsrc
if [[ -f "$ACTIVITY_TOOLSRC" ]] && grep -q "\[desktops\]" "$ACTIVITY_TOOLSRC"; then
    # Extract desktop UUIDs and names
    while IFS= read -r line; do
        if [[ "$line" =~ ^\[desktops\].*\]$ ]]; then
            # Header line, skip
            continue
        fi
        # Parse UUID = name format
        if [[ "$line" =~ ^[[:space:]]*([0-9a-f-]+)[[:space:]]*= ]]; then
            UUID="${BASH_REMATCH[1]}"
            # Try to get name from kwinrc
            NAME=$(grep -A5 "\[Desktop $UUID\]" "$KWINRC" 2>/dev/null | grep "^Name" | sed 's/.*= //' || echo "Unknown")
            jq --arg uuid "$UUID" --arg name "$NAME" \
               '.activities += [{"uuid": $uuid, "name": $name}]' >> /tmp/activity-config-export.json
        fi
    done < "$ACTIVITY_TOOLSRC"
fi

kdialog --msgbox "Activity configuration exported to /tmp/activity-config-export.json" 2>/dev/null || \
    whiptail --msgbox "Activity configuration exported to /tmp/activity-config-export.json" 0 0