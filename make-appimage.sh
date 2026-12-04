#!/bin/sh
set -eu

ARCH=$(uname -m)
export ARCH

# The template reads the manually generated version from ~/version.
# Do not add a VERSION=... line here.
export OUTPATH=./dist

# Tell the template how to identify the app and its desktop integration.
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/org.gnome.Usage.svg
export DESKTOP=/usr/share/applications/org.gnome.Usage.desktop

echo "Collecting GNOME Usage and its shared-library dependencies..."
quick-sharun /usr/bin/gnome-usage

echo "Adding GNOME Usage's GSettings schema to the AppImage..."
SCHEMA_DIR=./AppDir/usr/share/glib-2.0/schemas
mkdir -p "$SCHEMA_DIR"
cp /usr/share/glib-2.0/schemas/org.gnome.Usage.gschema.xml "$SCHEMA_DIR/"
glib-compile-schemas "$SCHEMA_DIR"

echo "Creating the AppImage..."
quick-sharun --make-appimage

echo "Running the template's AppImage test..."
quick-sharun --test ./dist/*.AppImage
