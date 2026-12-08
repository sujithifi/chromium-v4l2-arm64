#!/bin/sh
# Install this Chromium build to /opt/chromium-v4l2 (run from the unpacked
# release directory: sudo ./install.sh).
set -e
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
dest=/opt/chromium-v4l2
rm -rf "$dest.new"
mkdir -p "$dest.new"
cp -a "$here"/. "$dest.new"/
# Same layout as Brave: a system-wide CDM in /var/lib/widevine (Asahi
# widevine-installer) linked next to the browser binary.
ln -sfn /var/lib/widevine/WidevineCdm "$dest.new/WidevineCdm"
rm -rf "$dest.old"; [ -d "$dest" ] && mv "$dest" "$dest.old"
mv "$dest.new" "$dest"; rm -rf "$dest.old"
install -m 0755 "$dest/chromium-v4l2" /usr/local/bin/chromium-v4l2
install -m 0644 "$dest/chromium-v4l2.desktop" /usr/share/applications/chromium-v4l2.desktop
echo "Installed Chromium $(cat "$dest/VERSION") to $dest; launch 'Chromium (V4L2)' or run chromium-v4l2"
