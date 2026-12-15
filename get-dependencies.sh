#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	base-devel         \
	blueprint-compiler \
	desktop-file-utils \
	gdk-pixbuf2        \
	gettext            \
	gexiv2             \
	git                \
	glib2              \
	gtk4               \
	libadwaita         \
	libde265           \
	libheif            \
	meson              \
	ninja              \
	pkgconf            \
	vala

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building Scramble from source..."
echo "---------------------------------------------------------------"
git clone https://github.com/tobagin/scramble ./Scramble
(
	cd ./Scramble

	git fetch --tags origin
	TAG=$(git tag --sort=-v:refname | grep -viE 'rc|alpha|beta|pre' | head -1)
	git checkout "$TAG"
	echo "${TAG#v}" > ~/version

	python3 ../patches/build-fixes.py

	meson setup build --prefix=/usr --buildtype=release
	meson compile -C build
	meson install -C build
)
