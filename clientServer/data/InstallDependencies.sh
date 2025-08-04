#!/bin/bash
set -e

# VPN Client Setup: Install all required dependencies

# Must be run as root
if [[ $EUID -ne 0 ]]; then
  echo "This script must be run as root (use sudo)"
  exit 1
fi

# Update APT and install required packages
echo "[+] Updating package list..."
apt update

echo "[+] Installing dependencies: openvpn, easy-rsa..."
apt install -y openvpn easy-rsa

# Confirm installation
echo "Dependencies installed successfully."
echo "Installed versions:"
openvpn --version | head -n 1
easy-rsa --help | head -n 1
ssh -V

echo "Next step: setup Easy-RSA working directory and client tools."
