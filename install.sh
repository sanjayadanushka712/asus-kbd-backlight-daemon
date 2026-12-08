#!/usr/bin/env bash
# Install ASUS keyboard backlight auto-off daemon.
# Usage:
#   git clone https://github.com/sanjayadanushka712/asus-kbd-backlight-daemon.git
#   cd asus-kbd-backlight-daemon
#   sudo ./install.sh [brightness] [timeout_seconds]
#
# Examples:
#   sudo ./install.sh          # brightness=2 (medium), timeout=5s
#   sudo ./install.sh 3 10     # brightness=3 (high), timeout=10s
set -Eeuo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo ./install.sh [brightness] [timeout_seconds]" >&2
  exit 1
fi

BRIGHTNESS="${1:-2}"
TIMEOUT="${2:-5}"
SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

case "$BRIGHTNESS" in 1|2|3) ;; *) echo "Brightness must be 1, 2, or 3" >&2; exit 2 ;; esac
if ! [[ "$TIMEOUT" =~ ^[0-9]+$ ]] || [[ "$TIMEOUT" -lt 1 ]]; then
  echo "Timeout must be a positive integer (seconds)" >&2
  exit 2
fi

echo "==> Installing daemon"
install -Dm755 "$SRC_DIR/kbd-backlight-daemon.py" /usr/local/bin/kbd-backlight-daemon.py

echo "==> Installing systemd service (brightness=$BRIGHTNESS, timeout=${TIMEOUT}s)"
cat > /etc/systemd/system/kbd-backlight.service <<SERVICE
[Unit]
Description=ASUS keyboard backlight auto-off daemon
After=multi-user.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /usr/local/bin/kbd-backlight-daemon.py ${BRIGHTNESS} -t ${TIMEOUT}
Restart=on-failure
RestartSec=2

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now kbd-backlight.service

echo
echo "==> Installed and running."
systemctl --no-pager --full status kbd-backlight.service | sed -n '1,12p'
echo
echo "Change later:"
echo "  sudo ./install.sh 3 10"
echo "Uninstall:"
echo "  sudo ./uninstall.sh"
