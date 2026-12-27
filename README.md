# Flux Polymath Process Monitor (Niri)

The main script in this repo allows Flux Polymath to monitor the running and focused windows in a Niri session. This in turn allows Polymath to automatically switch profiles based on the focused window.

There are two main outputs:
1. The list of open windows
    - This allows Polymath to prompt the user which windows should be used by which profiles
2. The active window
    - This is used to detect which profile to switch to when focused is changed

## Requirements
- Niri is running as the session manager
- A Flux Keyboard is connected
- The accompanying software, Flux Polymath is installed
- API access is enabled in Flux Polymath
- The process monitor bridge is running (/opt/polymath/waylandMonitors/waylandProcessMonitor/processMonitorBridge.sh)
    - For convenience, a systemd service file has also been provided to run this as a user service

## Running

Once all requirements are satisfied, you can run this either as a standalone process or as a systemd service

For anything useful to happen when this runs you should also set up profiles in Flux Polymath, and set them to have associated applications

You'll know if it works if the keyboard is able to automatically change the active profile based on the focused window

### Standalone process

This runs in your terminal until you kill it

```bash
bash niri_window_monitor.bash
```

### systemd service

This runs in the background on user login. It assumes the script is in ~/.local/bin/

```bash
mkdir -p ~/.local/bin
cp niri_window_monitor.bash ~/.local/bin/
chmod 0750 ~/.local/bin/niri_window_monitor.bash

mkdir -p ~/.config/systemd/user/
ln -sfv "$(realpath niri-window-monitor.service)" ~/.config/systemd/user/
ln -sfv "$(realpath polymath-process-monitor-bridge.service)" ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now polymath-process-monitor-bridge.service
systemctl --user enable --now niri-window-monitor.service
```

### Quickstart systemd service

For convenience, a quickstart script has also been provided that does these steps

```bash
./quickstart.sh
```
