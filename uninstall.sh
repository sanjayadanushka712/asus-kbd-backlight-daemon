#!/usr/bin/env bash
# Uninstall ASUS keyboard backlight auto-off daemon.
set -Eeuo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo ./uninstall.sh" >&2
  exit 1
fi

systemctl disable --now kbd-backlight.service 2>/dev/null || true
rm -f /etc/systemd/system/kbd-backlight.service
rm -f /usr/local/bin/kbd-backlight-daemon.py
systemctl daemon-reload

# turn backlight back on (max) so keyboard isn't left dark
if [[ -w /sys/class/leds/asus::kbd_backlight/brightness ]]; then
  echo 3 > /sys/class/leds/asus::kbd_backlight/brightness || true
fi

echo "Uninstalled."
