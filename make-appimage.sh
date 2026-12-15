#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(cat ~/version)
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/io.github.tobagin.scramble.svg
export DESKTOP=/usr/share/applications/io.github.tobagin.scramble.desktop
export DEPLOY_GTK=1
export GTK_DIR=gtk-4.0
export DEPLOY_LOCALE=1
export STARTUPWMCLASS=io.github.tobagin.scramble # Default to Wayland's wmclass. For X11, GTK_CLASS_FIX will force the wmclass to be the Wayland one.
export GTK_CLASS_FIX=1

# Deploy dependencies
quick-sharun /usr/bin/scramble \
             /usr/lib/libgexiv2-0.16.so* \
             /usr/lib/libheif.so* \
             /usr/lib/libde265.so*

# Include appstream metadata so the About/release-notes dialog can read it
mkdir -p ./AppDir/share/metainfo
cp /usr/share/metainfo/io.github.tobagin.scramble.metainfo.xml ./AppDir/share/metainfo/

# Sanity checks
test -x ./AppDir/bin/scramble
test -f ./AppDir/share/metainfo/io.github.tobagin.scramble.metainfo.xml
ls ./AppDir/lib/libgexiv2-0.16.so* >/dev/null
ls ./AppDir/lib/libexiv2.so* >/dev/null
ls ./AppDir/lib/libheif.so* >/dev/null

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the final app
quick-sharun --test ./dist/*.AppImage
