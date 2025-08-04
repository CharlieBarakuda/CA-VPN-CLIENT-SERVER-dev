#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"


echo "[*] Updating package list..."
sudo apt update

echo "[*] Installing required dependencies..."
sudo apt install -y openvpn iptables-persistent curl

echo "[*] Installing the VPN server package..."
sudo dpkg -i "$SCRIPT_DIR/vpn-server-deb.deb"

echo "[*] Done. Checking OpenVPN service status..."
sudo systemctl status openvpn@server --no-pager
