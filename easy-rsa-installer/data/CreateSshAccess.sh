#!/bin/bash
set -e

KEY_PATH="$HOME/.ssh/id_rsa"
PUB_KEY_PATH="$KEY_PATH.pub"

echo "====================================="
echo " SSH Key Generator for VPN Access"
echo "====================================="

if [ -f "$KEY_PATH" ] && [ -f "$PUB_KEY_PATH" ]; then
  echo "[✓] SSH key already exists at $KEY_PATH"
  echo ""
  echo "Public key (send this to the CA admin):"
  echo "-----------------------------------------"
  cat "$PUB_KEY_PATH"
  echo "-----------------------------------------"
  exit 0
fi

echo "[!] No SSH key found. Generating new key pair..."

# Generate new key pair
ssh-keygen -t rsa -b 4096 -N "" -f "$KEY_PATH"

echo ""
echo "SSH key pair generated."
echo "Public key (send this to the CA admin):"
echo "-----------------------------------------"
cat "$PUB_KEY_PATH"
echo "-----------------------------------------"

echo ""
echo "Send the above key to your CA administrator so they can add it to:"
echo "   ~/.ssh/authorized_keys on the CA server"
