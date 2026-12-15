#!/usr/bin/env python3
"""Patches for building Scramble outside of its upstream x86_64 Flatpak."""

from pathlib import Path
import sys

if not Path("meson.build").is_file():
    sys.exit("error: run this script from the Scramble source tree")

# Upstream hardcodes the Debian/Flathub typelib directory when invoking
# blueprint-compiler; Arch keeps typelibs in /usr/lib/girepository-1.0.
meson = Path("meson.build")
text = meson.read_text()
old = "/usr/lib/x86_64-linux-gnu/girepository-1.0"
new = "/usr/lib/girepository-1.0"
count = text.count(old)
if count != 4:
    sys.exit(f"error: expected 4 typelib paths in meson.build, found {count}")
meson.write_text(text.replace(old, new))

# Allow the About dialog to find the bundled metainfo.xml inside the AppImage.
about = Path("src/dialogs/AboutDialog.vala")
text = about.read_text()
old_paths = """                string[] possible_paths = {
                    Path.build_filename("/app/share/metainfo", @"$(Config.APP_ID).metainfo.xml"),
                    Path.build_filename("/usr/share/metainfo", @"$(Config.APP_ID).metainfo.xml"),
                    Path.build_filename(Environment.get_user_data_dir(), "metainfo", @"$(Config.APP_ID).metainfo.xml")
                };"""
new_paths = """                string sharun_dir = Environment.get_variable("SHARUN_DIR") ?? "/usr";
                string system_metainfo_dir = (sharun_dir != "")
                    ? Path.build_filename(sharun_dir, "share/metainfo")
                    : "/usr/share/metainfo";
                string[] possible_paths = {
                    Path.build_filename("/app/share/metainfo", @"$(Config.APP_ID).metainfo.xml"),
                    Path.build_filename(system_metainfo_dir, @"$(Config.APP_ID).metainfo.xml"),
                    Path.build_filename("/usr/share/metainfo", @"$(Config.APP_ID).metainfo.xml"),
                    Path.build_filename(Environment.get_user_data_dir(), "metainfo", @"$(Config.APP_ID).metainfo.xml")
                };"""
if old_paths not in text:
    sys.exit("error: could not find metainfo path list in AboutDialog.vala")
about.write_text(text.replace(old_paths, new_paths))

print("Applied Scramble build fixes")
