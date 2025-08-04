#!/bin/bash
set -e

# Configurable paths
EASYRSA_DIR="/etc/easy-rsa-ca"
PKI="$EASYRSA_DIR/pki"
OUTPUT_DIR="$EASYRSA_DIR/ovpn-configs"
mkdir -p "$OUTPUT_DIR"

echo "-------------------------------------"
echo " OVPN Client Config Generator (CA) "
echo "-------------------------------------"

# Ask for client name
read -p "[?] Enter client name (must match cert name): " CLIENT_NAME

# Ask for VPN server address or IP
read -p "[?] Enter VPN server address (e.g. vpn.example.com): " SERVER_ADDRESS

# Check required files
REQUIRED_FILES=(
  "$PKI/ca.crt"
  "$PKI/issued/${CLIENT_NAME}.crt"
  "$PKI/private/${CLIENT_NAME}.key"
  "$EASYRSA_DIR/ta.key"
)

for file in "${REQUIRED_FILES[@]}"; do
  if [ ! -f "$file" ]; then
    echo "Missing file: $file"
    exit 1
  fi
done

# Define output file
OVPN_FILE="$OUTPUT_DIR/${CLIENT_NAME}.ovpn"

# Create the .ovpn config
cat > "$OVPN_FILE" <<EOF
client
dev tun
proto udp
remote $SERVER_ADDRESS 1194
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
cipher AES-256-CBC
auth SHA256
key-direction 1
verb 3

<ca>
$(cat "$PKI/ca.crt")
</ca>

<cert>
$(cat "$PKI/issued/${CLIENT_NAME}.crt")
</cert>

<key>
$(cat "$PKI/private/${CLIENT_NAME}.key")
</key>

<tls-auth>
$(cat "$EASYRSA_DIR/ta.key")
</tls-auth>
EOF

# Secure the file
chmod 600 "$OVPN_FILE"

echo ""
echo ".ovpn config created at: $OVPN_FILE"

# Ask if the user wants to transfer the file
read -p "[?] Do you want to transfer this .ovpn file to a client server now? (y/n): " TRANSFER_ANSWER

if [[ "$TRANSFER_ANSWER" =~ ^[Yy]$ ]]; then
  read -p "[?] Enter destination SSH address (e.g., user@client-ip): " CLIENT_SSH
  read -p "[?] Enter destination path (e.g., /etc/openvpn/client/): " CLIENT_PATH

  echo "[+] Transferring .ovpn file to $CLIENT_SSH:$CLIENT_PATH"
  scp "$OVPN_FILE" "$CLIENT_SSH:$CLIENT_PATH"
  echo "Transfer complete."
else
  echo "Skipped transfer."
fi
