#!/usr/bin/env sh
set -e

# Install core packages
sudo -E dnf -y upgrade
sudo -E dnf -y install dnf-automatic dnf-plugins-core

# Install Caddy
sudo -E dnf -y copr enable @caddy/caddy
sudo -E dnf -y install caddy

# Create files
mkdir -p /var/web

# Enable services
systemctl enable dnf-automatic.timer --now
systemctl enable caddy --now
