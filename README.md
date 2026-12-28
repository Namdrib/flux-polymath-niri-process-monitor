# Flux Polymath Niri Process Monitor

The main script in this repo monitors the running and focused windows in a Niri session, and passes this information to the Flux Polymath API. This in turn allows Polymath to automatically switch profiles based on the focused window.

There are two main outputs of the script:
1. The list of open windows
    - This allows Polymath to prompt the user which windows should be associated with which profiles
2. The active window
    - This is used to detect which profile to switch to when focused is changed

Both of these are sent to the Polymath Wayland process monitor bridge via DBus. The process monitor bridge handles all upstream data flows from there

## Requirements
- [Niri](https://github.com/niri-wm/niri) is running as the session manager
- A [Flux Keyboard](https://fluxkeyboard.com/) is connected
- The accompanying [Flux Polymath](https://fluxkeyboard.com/updates/) software is installed
- [API access is enabled](https://fluxkeyboard.com/documentation/#flux-api) in Flux Polymath
- [The Wayland process monitor bridge](https://github.com/FluxKeyboard/flux_api/blob/main/Examples/WaylandProcessMonitors/processMonitorBridge.sh) is running
    - On Arch Linux and its derivatives, it is installed at `/opt/polymath/waylandMonitors/waylandProcessMonitor/processMonitorBridge.sh`
    - Check your distribution for the correct installation location
    - For convenience, a systemd service file has also been provided to run this as a user service

## Running

Once all requirements are satisfied, you can run this either as a standalone process or as a systemd service

For anything useful to happen when this runs you should also set up profiles in Flux Polymath, and set them to have associated applications

You'll know if it works if the keyboard is able to automatically change the active profile based on the focused window

### Standalone process

This runs in your terminal until you kill it

```bash
bash flux-polymath-niri-process-monitor.bash
```

### systemd service

This runs in the background on user login. It assumes the script is in ~/.local/bin/

```bash
mkdir -p ~/.local/bin
cp flux-polymath-niri-process-monitor.bash ~/.local/bin/
chmod 0750 ~/.local/bin/flux-polymath-niri-process-monitor.bash

mkdir -p ~/.config/systemd/user/
ln -sfv "$(realpath flux-polymath-niri-process-monitor.service)" ~/.config/systemd/user/
ln -sfv "$(realpath flux-polymath-process-monitor-bridge.service)" ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now flux-polymath-process-monitor-bridge.service
systemctl --user enable --now flux-polymath-niri-process-monitor.service
```

### Quickstart systemd service

For convenience, a quickstart script has also been provided that does these steps

```bash
./quickstart.sh
```
