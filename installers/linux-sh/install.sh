#!/usr/bin/env bash

set -euo pipefail

# Check if sudo is available
if command -v sudo >/dev/null 2>&1; then
    PRIV_ESC="sudo"
# If sudo is not available, check if doas is available
elif command -v doas >/dev/null 2>&1; then
    PRIV_ESC="doas"
else
    echo "Error: Neither sudo nor doas is installed. Please install one of them."
    exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is not installed. Please install it (e.g. \`pacman -S jq\` or \`apt install jq\`)."
    exit 1
fi

ACTION="install"

if [ "$1" = "--uninstall" ]; then
    ACTION="uninstall"
    shift
fi

BRANCH="${1:-stable}"

case "$BRANCH" in
    stable|canary)
        # Valid branch, do nothing
        ;;
    *)
        echo "Invalid branch: $BRANCH. Please choose 'stable', 'canary'."
        exit 1
        ;;
esac

GITHUB_ORG="MeguminSama"
REPO_NAME="influx-launcher"

ASSET_NAME="influx-$BRANCH"

if [ "$ACTION" = "uninstall" ]; then
    echo "Uninstalling influx $BRANCH..."

    # Remove the binary
    $PRIV_ESC rm -f "/usr/bin/influx-$BRANCH"

    # Check if all three binaries are deleted
    if [ ! -f "/usr/bin/influx-stable" ] && \
       [ ! -f "/usr/bin/influx-canary" ] && \
       [ ! -f "/usr/bin/influx-ptb" ]; then
        # Remove the shared library if all binaries are gone
        $PRIV_ESC rm -f "/usr/lib/libinflux_launcher.so"
        $PRIV_ESC ldconfig /usr/lib
    fi

    # Remove icons
    HICOLOR="/usr/share/icons/hicolor"
    $PRIV_ESC rm -f "$HICOLOR/16x16/apps/influx-$BRANCH.png"
    $PRIV_ESC rm -f "$HICOLOR/32x32/apps/influx-$BRANCH.png"
    $PRIV_ESC rm -f "$HICOLOR/48x48/apps/influx-$BRANCH.png"
    $PRIV_ESC rm -f "$HICOLOR/64x64/apps/influx-$BRANCH.png"
    $PRIV_ESC rm -f "$HICOLOR/128x128/apps/influx-$BRANCH.png"
    $PRIV_ESC rm -f "$HICOLOR/256x256/apps/influx-$BRANCH.png"
    $PRIV_ESC rm -f "$HICOLOR/512x512/apps/influx-$BRANCH.png"
    $PRIV_ESC rm -f "$HICOLOR/1024x1024/apps/influx-$BRANCH.png"

    # Update icon cache
    $PRIV_ESC gtk-update-icon-cache /usr/share/icons/hicolor/ || true

    # Remove desktop entry
    if [ "$BRANCH" = "stable" ]; then
        DESKTOP_ENTRY_FILENAME="influx.desktop"
    else
        DESKTOP_ENTRY_FILENAME="influx-$BRANCH.desktop"
    fi

    $PRIV_ESC rm -f "/usr/share/applications/$DESKTOP_ENTRY_FILENAME"

    echo "Uninstallation complete!"
    exit 0
fi

# Convert BRANCH to uppercase or capitalize as needed
if [ "$BRANCH" = "ptb" ]; then
    BRANCH_UPPER="PTB"
else
    BRANCH_UPPER=$(echo "$BRANCH" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')
fi

LATEST_RELEASE=$(curl -fsSL "https://api.github.com/repos/$GITHUB_ORG/$REPO_NAME/releases/latest")

VERSION=$(echo "$LATEST_RELEASE" | jq -r '.tag_name')

if [ -z "$VERSION" ] || [ "$VERSION" = "null" ]; then
    echo "Failed to fetch the latest release. Please try again or open an issue on GitHub."
    exit 1
fi

ASSET_FILENAME="${ASSET_NAME}-${VERSION}.tar.gz"

echo "Downloading influx $BRANCH $VERSION ($ASSET_FILENAME) from GitHub..."

DOWNLOAD_URL=$(echo "$LATEST_RELEASE" | jq -r --arg asset "$ASSET_FILENAME" \
    '.assets[] | select(.name == $asset) | .browser_download_url')

if [ -z "$DOWNLOAD_URL" ] || [ "$DOWNLOAD_URL" = "null" ]; then
    echo "Failed to fetch the download URL. Please try again or open an issue on GitHub."
    exit 1
fi

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

curl -fsSL -o "$TEMP_DIR/$ASSET_FILENAME" "$DOWNLOAD_URL"
echo "Download successful!"

tar -xzf "$TEMP_DIR/$ASSET_FILENAME" -C "$TEMP_DIR"
echo "Extraction successful!"

echo "Installing influx $BRANCH $VERSION..."

$PRIV_ESC install -Dm 755 "$TEMP_DIR/influx-$BRANCH" /usr/bin/

OTHER_BRANCHES=$(ls /usr/bin | grep 'influx-' | grep -v "influx-$BRANCH" || true)

if [ -n "$OTHER_BRANCHES" ]; then
    # TODO: Maybe add a version flag to check if the other branches are outdated?
    echo "Warning: The following influx branches are also installed. If they are outdated, consider updating them too:"
    echo "$OTHER_BRANCHES"
fi

$PRIV_ESC install -Dm 644 "$TEMP_DIR/libinflux_launcher.so" /usr/lib/
$PRIV_ESC ldconfig /usr/lib

if [ "$BRANCH" = "stable" ]; then
    DESKTOP_ENTRY_NAME="influx"
    DESKTOP_ENTRY_FILENAME="influx.desktop"
else
    DESKTOP_ENTRY_NAME="influx $BRANCH_UPPER"
    DESKTOP_ENTRY_FILENAME="influx-$BRANCH.desktop"
fi

HICOLOR="/usr/share/icons/hicolor"

$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-16x16.png" "$HICOLOR/16x16/apps/influx-$BRANCH.png"
$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-32x32.png" "$HICOLOR/32x32/apps/influx-$BRANCH.png"
$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-48x48.png" "$HICOLOR/48x48/apps/influx-$BRANCH.png"
$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-64x64.png" "$HICOLOR/64x64/apps/influx-$BRANCH.png"
$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-128x128.png" "$HICOLOR/128x128/apps/influx-$BRANCH.png"
$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-256x256.png" "$HICOLOR/256x256/apps/influx-$BRANCH.png"
$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-512x512.png" "$HICOLOR/512x512/apps/influx-$BRANCH.png"
$PRIV_ESC install -Dm644 "$TEMP_DIR/icons/icon-1024x1024.png" "$HICOLOR/1024x1024/apps/influx-$BRANCH.png"

$PRIV_ESC gtk-update-icon-cache /usr/share/icons/hicolor/ || true

DESKTOP_ENTRY="[Desktop Entry]
Name=$DESKTOP_ENTRY_NAME
Comment=$DESKTOP_ENTRY_NAME Launcher
GenericName=Internet Messenger
Exec=/usr/bin/influx-$BRANCH
Icon=influx-$BRANCH
Terminal=false
Type=Application
Categories=Network;InstantMessaging;
StartupWMClass=influx-$BRANCH"

echo "$DESKTOP_ENTRY" | $PRIV_ESC tee "/usr/share/applications/$DESKTOP_ENTRY_FILENAME" > /dev/null

echo "Desktop entry written to /usr/share/applications/$DESKTOP_ENTRY_FILENAME"
