# asus-kbd-backlight-daemon

Auto-off keyboard backlight daemon for ASUS laptops. Turns on when you type, turns off after 5 seconds of inactivity — like Windows behavior.

## Features

- **Auto-off** — backlight turns off after idle (default 5s, configurable)
- **3 brightness levels** — low (1), medium (2), high (3)
- **Lightweight** — single Python script, no pip dependencies
- **systemd service** — starts at boot, restarts on failure

## Requirements

- ASUS laptop exposing `/sys/class/leds/asus::kbd_backlight/brightness`
- Linux with Python 3
- `root` for install (the service reads `/dev/input/...` and writes sysfs)

## Install (one command)

```bash
git clone https://github.com/sanjayadanushka712/asus-kbd-backlight-daemon.git
cd asus-kbd-backlight-daemon
sudo ./install.sh
```

Defaults: brightness **2** (medium), timeout **5** seconds.

Custom:

```bash
sudo ./install.sh 3 10   # brightness=high, timeout=10s
sudo ./install.sh 1 5    # brightness=low, timeout=5s
```

The installer copies the daemon to `/usr/local/bin/kbd-backlight-daemon.py`, writes `/etc/systemd/system/kbd-backlight.service`, and enables it.

## Check status

```bash
systemctl status kbd-backlight
journalctl -u kbd-backlight -f
```

## Change brightness / timeout later

Re-run the installer with new values (safe to re-run):

```bash
sudo ./install.sh 3 8
```

Or edit the service directly:

```bash
sudo systemctl edit --full kbd-backlight.service
sudo systemctl daemon-reload
sudo systemctl restart kbd-backlight
```

## Uninstall

```bash
sudo ./uninstall.sh
```

This stops the service, removes the installed files, and restores the backlight to max.

## Manual run (no install)

```bash
sudo python3 kbd-backlight-daemon.py 2           # medium, 5s
sudo python3 kbd-backlight-daemon.py 1 -t 10     # low, 10s
```

## How it works

The daemon listens for key-press events on the i8042 keyboard input device (`/dev/input/by-path/platform-i8042-serio-0-event-kbd`). On each key press it sets the ASUS keyboard backlight brightness and (re)starts an idle timer; when the timer fires, it sets brightness to `0`.

## License

MIT (see script header / use as you like).
