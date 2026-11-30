#!/usr/bin/env bash
# install.sh - Full installation of KDE dynamic virtual desktop & activities

set -euo pipefail

REPO_DIR="${KDE_DYNAMIC_VD_DIR:-$HOME/kde-dynamic-virtual-desktop-activities}"

echo "=== KDE Dynamic Virtual Desktop & Activities Installation ==="
echo ""

# Step 1: Check prerequisites
echo "Checking prerequisites..."
command -v qdbus >/dev/null 2>&1 || { echo >&2 "qdbus required but not found. Aborting."; exit 1; }
command -v patch >/dev/null 2>&1 || { echo >&2 "patch required but not found. Aborting."; exit 1; }
echo "Prerequisites OK."
echo ""

# Step 2: Clone or verify repo
echo "Setting up repository..."
if [[ -d "$REPO_DIR/.git" ]]; then
    echo "Repository already exists at $REPO_DIR"
    cd "$REPO_DIR"
    git pull --ff-only 2>/dev/null || {
        echo "Warning: git pull failed, using existing files."
    }
else
    git clone https://github.com/karel950505/kde-dynamic-virtual-desktop-activities.git "$REPO_DIR"
    cd "$REPO_DIR"
fi

# Step 3: Make scripts executable
echo "Making scripts executable..."
chmod +x "$REPO_DIR"/scripts/*.sh

# Step 4: Backup existing configs
echo "Backing up existing KDE configurations..."
mkdir -p "$REPO_DIR"/backups
[[ -f ~/.config/kwinrc ]] && cp ~/.config/kwinrc "$REPO_DIR"/backups/kwinrc.backup || true
[[ -f ~/.config/activity_toolsrc ]] && cp ~/.config/activity_toolsrc "$REPO_DIR"/backups/activity_toolsrc.backup || true
[[ -f ~/.config/khotkeysrc ]] && cp ~/.config/khotkeysrc "$REPO_DIR"/backups/khotkeysrc.backup || true
echo "Backups saved to $REPO_DIR/backups/"
echo ""

# Step 5: Apply patches
echo "Applying KDE configuration patches..."
cd "$REPO_DIR"

echo "  -> Applying kwinrc.patch..."
patch -p0 < patches/kwinrc.patch

echo "  -> Applying activity_toolsrc.patch..."
patch -p0 < patches/activity_toolsrc.patch

echo "  -> Applying khotkeysrc.patch..."
patch -p0 < patches/khotkeysrc.patch
echo "All patches applied."
echo ""

# Step 6: Run setup
echo "Configuring dynamic desktops..."
cd "$REPO_DIR"
./scripts/setup-dynamic-desktops.sh 4 4

# Step 7: Verify installation
echo ""
echo "=== Installation Complete ==="
echo ""
echo "Your KDE setup now includes:"
echo "  - Dynamic virtual desktop grid (4x4 = 16 desktops)"
echo "  - 126 named activities (Activity_01 through Activity_126)"
echo "  - Keyboard shortcuts: Meta+F1 through Meta+F5"
echo "  - Activity management scripts in $REPO_DIR/scripts/"
echo ""
echo "Recommended next steps:"
echo "  1. Log out and log back in, OR"
echo "  2. Run: kwin_x11 --replace"
echo "  3. Test activity creation: ./scripts/create-activity.sh"
echo "  4. List activities: ./scripts/list-activities.sh"
echo ""
echo "For help, run: ./scripts/list-activities.sh or consult docs/README.md"