#!/usr/bin/env bash
# export-activity-config.sh - Export activity and desktop configuration to JSON safely

set -euo pipefail

OUTPUT_FILE="${1:-activity-config-export.json}"
KWINRC="${KWINRC:-$HOME/.config/kwinrc}"
ACTIVITY_TOOLSRC="${ACTIVITY_TOOLSRC:-$HOME/.config/activity_toolsrc}"

command -v jq >/dev/null 2>&1 || { echo >&2 "Error: jq is required but not installed."; exit 1; }

# Gather kwinrc desktops configuration
NUMBER="null"
ROWS="null"
COLS="null"

if [[ -f "$KWINRC" ]]; then
    NUM_VAL=$(grep -E "^Number=" "$KWINRC" | tail -n 1 | cut -d= -f2 || true)
    ROWS_VAL=$(grep -E "^Rows=" "$KWINRC" | tail -n 1 | cut -d= -f2 || true)
    COLS_VAL=$(grep -E "^Columns=" "$KWINRC" | tail -n 1 | cut -d= -f2 || true)

    [[ -n "$NUM_VAL" && "$NUM_VAL" =~ ^[0-9]+$ ]] && NUMBER="$NUM_VAL"
    [[ -n "$ROWS_VAL" && "$ROWS_VAL" =~ ^[0-9]+$ ]] && ROWS="$ROWS_VAL"
    [[ -n "$COLS_VAL" && "$COLS_VAL" =~ ^[0-9]+$ ]] && COLS="$COLS_VAL"
fi

# Gather activities from D-Bus if available
ACTIVITIES_JSON="[]"
if command -v qdbus >/dev/null 2>&1; then
    ACT_ITEMS=()
    while IFS= read -r uuid; do
        [[ -z "$uuid" ]] && continue
        name=$(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ActivityName "$uuid" 2>/dev/null || true)
        ACT_ITEMS+=("$(jq -n --arg uuid "$uuid" --arg name "$name" '{uuid: $uuid, name: $name}')")
    done < <(qdbus org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.ListActivities 2>/dev/null || true)

    if [[ ${#ACT_ITEMS[@]} -gt 0 ]]; then
        ACTIVITIES_JSON=$(printf '%s\n' "${ACT_ITEMS[@]}" | jq -s '.')
    fi
fi

# Gather desktops mapping from activity_toolsrc if present
DESKTOPS_JSON="[]"
if [[ -f "$ACTIVITY_TOOLSRC" ]]; then
    DESK_ITEMS=()
    in_desktops=0
    while IFS= read -r line || [[ -n "$line" ]]; do
        line=$(echo "$line" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
        if [[ "$line" =~ ^\[(.*)\]$ ]]; then
            if [[ "${BASH_REMATCH[1]}" == "desktops" ]]; then
                in_desktops=1
            else
                in_desktops=0
            fi
            continue
        fi

        if [[ $in_desktops -eq 1 && "$line" =~ ^([0-9a-fA-F-]+)=(.*)$ ]]; then
            u="${BASH_REMATCH[1]}"
            d="${BASH_REMATCH[2]}"
            DESK_ITEMS+=("$(jq -n --arg uuid "$u" --arg desktop "$d" '{uuid: $uuid, desktop: $desktop}')")
        fi
    done < "$ACTIVITY_TOOLSRC"

    if [[ ${#DESK_ITEMS[@]} -gt 0 ]]; then
        DESKTOPS_JSON=$(printf '%s\n' "${DESK_ITEMS[@]}" | jq -s '.')
    fi
fi

# Build single JSON document atomically via a temporary file
TMP_OUT=$(mktemp)
jq -n \
    --argjson number "$NUMBER" \
    --argjson rows "$ROWS" \
    --argjson cols "$COLS" \
    --argjson activities "$ACTIVITIES_JSON" \
    --argjson desktops "$DESKTOPS_JSON" \
    '{
        kwinrc: {
            number: $number,
            rows: $rows,
            cols: $cols
        },
        activities: $activities,
        desktops: $desktops
    }' > "$TMP_OUT"

mv "$TMP_OUT" "$OUTPUT_FILE"

MSG="Activity configuration exported to $OUTPUT_FILE"
echo "$MSG"
if command -v kdialog >/dev/null 2>&1; then
    kdialog --msgbox "$MSG" 2>/dev/null || true
elif command -v whiptail >/dev/null 2>&1; then
    whiptail --msgbox "$MSG" 10 60 2>/dev/null || true
fi
