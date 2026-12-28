#!/usr/bin/sh

# Install the script
mkdir -p ~/.local/bin
cp flux-polymath-niri-process-monitor.bash ~/.local/bin/
chmod 0750 ~/.local/bin/flux-polymath-niri-process-monitor.bash

# Install the systemd services
mkdir -p ~/.config/systemd/user/
ln -sfv "$(realpath flux-polymath-niri-process-monitor.service)" ~/.config/systemd/user/
ln -sfv "$(realpath flux-polymath-process-monitor-bridge.service)" ~/.config/systemd/user/

systemctl --user daemon-reload
systemctl --user enable --now flux-polymath-process-monitor-bridge.service
systemctl --user enable --now flux-polymath-niri-process-monitor.service
