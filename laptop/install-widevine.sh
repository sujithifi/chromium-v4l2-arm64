#!/bin/sh
# Download the arm64 Widevine CDM from Google (ChromeOS LaCrOS image) and adapt
# it for regular Linux, using the Asahi Linux widevine-installer (pinned).
# The CDM is proprietary; you will be shown its license and asked to accept.
# Run: sudo ./install-widevine.sh
set -e
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
if [ -f /var/lib/widevine/WidevineCdm/manifest.json ]; then
  echo "Widevine already installed in /var/lib/widevine (shared with Brave); nothing to do."
  exit 0
fi
command -v unsquashfs >/dev/null || apt-get install -y squashfs-tools
rev=eab8c668ad3f9db27a444ee1f94b82d8f3ab5336
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
for f in widevine-installer widevine_fixup.py; do
  curl -fsSL -o "$tmp/$f" "https://raw.githubusercontent.com/AsahiLinux/widevine-installer/$rev/$f"
done
COPY_CONFIGS=0 INSTALL_BASE=/var/lib/widevine sh "$tmp/widevine-installer"
echo "Widevine installed in /var/lib/widevine; restart chromium-v4l2."
