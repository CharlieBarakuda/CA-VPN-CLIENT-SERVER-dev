#!/bin/bash
set -e

# Configuration
EASYRSA_DIR="/etc/easy-rsa-ca"
PKI_DIR="$EASYRSA_DIR/pki"
VPN_DEST_DIR="/etc/openvpn/server"

echo "---------------------------------------"
echo " OpenVPN File Transfer (CA to Server) "
echo "---------------------------------------"

# Prompt for server info
read -p "[?] Enter VPN server SSH address (e.g., yc-user@1.2.3.4): " SSH_DEST

# Install OpenVPN temporarily to generate ta.key
echo "[+] Installing OpenVPN temporarily to generate ta.key..."
sudo apt update
sudo apt install -y openvpn

# Generate ta.key
echo "[+] Generating ta.key..."
openvpn --genkey secret "$EASYRSA_DIR/ta.key"

# Verify required files exist (with name 'vpn-server')
for f in "$PKI_DIR/ca.crt" "$PKI_DIR/issued/vpn-server.crt" "$PKI_DIR/private/vpn-server.key" "$EASYRSA_DIR/ta.key"; do
  [ -f "$f" ] || { echo "Error: File $f not found."; exit 1; }
done

# Create destination directory on VPN server
echo "[+] Creating OpenVPN directory on VPN server..."
ssh "$SSH_DEST" "sudo mkdir -p $VPN_DEST_DIR"

# Transfer files using tee with same names
echo "[+] Transferring files using tee..."

# ca.crt
echo "[+] > ca.crt"
cat "$PKI_DIR/ca.crt" | ssh "$SSH_DEST" "sudo tee $VPN_DEST_DIR/ca.crt > /dev/null"

# vpn-server.crt
echo "[+] > vpn-server.crt"
cat "$PKI_DIR/issued/vpn-server.crt" | ssh "$SSH_DEST" "sudo tee $VPN_DEST_DIR/vpn-server.crt > /dev/null"

# vpn-server.key
echo "[+] > vpn-server.key"
cat "$PKI_DIR/private/vpn-server.key" | ssh "$SSH_DEST" "sudo tee $VPN_DEST_DIR/vpn-server.key > /dev/null"

# ta.key
echo "[+] > ta.key"
cat "$EASYRSA_DIR/ta.key" | ssh "$SSH_DEST" "sudo tee $VPN_DEST_DIR/ta.key > /dev/null"

# Set secure permissions
echo "[+] Setting permissions on VPN server..."
ssh "$SSH_DEST" "sudo chmod 600 $VPN_DEST_DIR/vpn-server.key && sudo chown root:root $VPN_DEST_DIR/*"

# Uninstall OpenVPN
echo "[+] Removing OpenVPN from CA server..."
sudo apt remove --purge -y openvpn
sudo apt autoremove -y

# Done
echo "All files transferred securely using tee, and OpenVPN removed from CA."
