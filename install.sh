#!/usr/bin/env bash
# install.sh - Installation and configuration for KDE dynamic virtual desktops & activities

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="${KDE_DYNAMIC_VD_DIR:-$SCRIPT_DIR}"

echo "=== KDE Dynamic Virtual Desktop & Activities Installation ==="
echo ""

# Step 1: Check prerequisites
echo "Checking prerequisites..."
MISSING=()
command -v qdbus >/dev/null 2>&1 || MISSING+=("qdbus (libqt5-sql or qttools5-dev-tools / qt6-tools)")
command -v jq >/dev/null 2>&1 || MISSING+=("jq")

if [[ ${#MISSING[@]} -gt 0 ]]; then
    echo "Warning: The following recommended dependencies were not found:"
    for m in "${MISSING[@]}"; do
        echo "  - $m"
    done
    echo "Some features may not function without them."
    echo ""
fi

# Step 2: Make scripts executable
echo "Making scripts executable..."
chmod +x "$REPO_DIR"/scripts/*.sh

# Step 3: Backup existing configs
echo "Backing up existing KDE configurations..."
BACKUP_DIR="$REPO_DIR/backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
[[ -f "$CONFIG_HOME/kwinrc" ]] && cp "$CONFIG_HOME/kwinrc" "$BACKUP_DIR/kwinrc.backup" || true
[[ -f "$CONFIG_HOME/activity_toolsrc" ]] && cp "$CONFIG_HOME/activity_toolsrc" "$BACKUP_DIR/activity_toolsrc.backup" || true
[[ -f "$CONFIG_HOME/khotkeysrc" ]] && cp "$CONFIG_HOME/khotkeysrc" "$BACKUP_DIR/khotkeysrc.backup" || true
echo "Backups saved to $BACKUP_DIR/"
echo ""

# Step 4: Apply optional custom patches (with safety checks)
if [[ "${APPLY_RAW_PATCHES:-0}" == "1" ]]; then
    echo "Applying raw patch files (requested via APPLY_RAW_PATCHES=1)..."
    cd "$REPO_DIR"
    if command -v patch >/dev/null 2>&1; then
        [[ -f patches/kwinrc.patch ]] && patch -p0 -N < patches/kwinrc.patch || echo "Note: kwinrc.patch skipped or already applied."
        [[ -f patches/activity_toolsrc.patch ]] && patch -p0 -N < patches/activity_toolsrc.patch || echo "Note: activity_toolsrc.patch skipped or already applied."
        [[ -f patches/khotkeysrc.patch ]] && patch -p0 -N < patches/khotkeysrc.patch || echo "Note: khotkeysrc.patch skipped or already applied."
    else
        echo "Warning: 'patch' command not available. Skipping raw patches."
    fi
    echo ""
fi

# Step 5: Configure dynamic desktops cleanly
echo "Configuring dynamic desktops (4 rows x 4 columns = 16 desktops)..."
"$REPO_DIR/scripts/setup-dynamic-desktops.sh" 4 4

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Your KDE setup now includes:"
echo "  - Dynamic virtual desktop grid (4x4 = 16 desktops)"
echo "  - Activity management scripts in $REPO_DIR/scripts/"
echo ""
echo "Recommended next steps:"
echo "  1. Test listing activities:  ./scripts/list-activities.sh"
echo "  2. Test activity creation:  ./scripts/create-activity.sh"
echo "  3. Test desktop resizing:   ./scripts/resize-desktops.sh 3 3"
echo "  4. Export config backup:    ./scripts/export-activity-config.sh"
echo ""
echo "For more options, consult docs/USAGE.md or docs/README.md"
