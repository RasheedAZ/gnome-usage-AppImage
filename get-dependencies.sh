#!/bin/sh
set -eu

echo "Removing unnecessary packages..."
get-debloated-pkgs --add-common --prefer-nano

echo "Installing build tools and GNOME Usage dependencies..."
pacman -Syu --noconfirm --needed \
  base-devel \
  git \
  meson \
  ninja \
  pkgconf \
  vala \
  gettext \
  libgee \
  gtk4 \
  json-glib \
  libgtop \
  libnm \
  libadwaita \
  tinysparql

echo "Downloading GNOME Usage source..."
git clone https://gitlab.gnome.org/GNOME/gnome-usage.git source

echo "Recording the source version..."
VERSION="$(git -C source describe --tags --always 2>/dev/null || git -C source rev-parse --short HEAD)"
printf '%s\n' "$VERSION" > "$HOME/version"
echo "Source version: $VERSION"

echo "Configuring the build..."
meson setup source/build source \
  --prefix=/usr \
  --buildtype=release

echo "Compiling GNOME Usage..."
meson compile -C source/build

echo "Installing GNOME Usage into the build environment..."
meson install -C source/build

echo "Build and installation finished."
