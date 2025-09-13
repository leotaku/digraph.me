#!/usr/bin/env sh
set -e

# Install core packages
sudo -E dnf -y upgrade
sudo -E dnf -y install dnf-automatic dnf-plugins-core

# Install caddy
sudo -E dnf -y copr enable @caddy/caddy
sudo -E dnf -y install caddy

# Install php
sudo -E dnf -y install php-fpm php-dom

# Create files
mkdir -p /var/web

# Enable services
systemctl enable dnf-automatic.timer
systemctl enable caddy
systemctl enable php-fpm
