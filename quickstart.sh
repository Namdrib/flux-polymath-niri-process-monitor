#!/usr/bin/sh

# Install the script
mkdir -p ~/.local/bin
cp niri_window_monitor.bash ~/.local/bin/
chmod 0750 ~/.local/bin/niri_window_monitor.bash

# Install the systemd services
mkdir -p ~/.config/systemd/user/
ln -sfv "$(realpath niri-window-monitor.service)" ~/.config/systemd/user/
ln -sfv "$(realpath polymath-process-monitor-bridge.service)" ~/.config/systemd/user/

systemctl --user daemon-reload
systemctl --user enable --now polymath-process-monitor-bridge.service
systemctl --user enable --now niri-window-monitor.service
