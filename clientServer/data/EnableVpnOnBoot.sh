#!/bin/bash
set -e

# Script to enable OpenVPN client using a given .ovpn file and configure it to run on boot using systemd

# Prompt for client name
read -p "[?] Enter client name (e.g., client1): " CLIENT_NAME

# Define paths
SRC_OVPN="/etc/openvpn/easy-rsa-client/ovpn-configs/${CLIENT_NAME}.ovpn"
DST_CONF="/etc/openvpn/client/${CLIENT_NAME}.conf"

# Check if source OVPN file exists
if [ ! -f "$SRC_OVPN" ]; then
  echo "OVPN file not found: $SRC_OVPN"
  exit 1
fi

# Ensure destination directory exists
sudo mkdir -p /etc/openvpn/client

# Copy OVPN to systemd-compatible location
sudo cp "$SRC_OVPN" "$DST_CONF"

# Strip .conf extension from unit name
UNIT_NAME="${CLIENT_NAME%.conf}"

# Enable OpenVPN service for this client
sudo systemctl enable openvpn-client@"$UNIT_NAME"

# Start it now
sudo systemctl start openvpn-client@"$UNIT_NAME"

STATUS=$(systemctl is-active openvpn-client@"$UNIT_NAME")
echo "[✓] VPN service status: $STATUS"

# Prompt to exit
read -p "Press Enter to continue..."

