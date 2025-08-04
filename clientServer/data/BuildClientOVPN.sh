#!/bin/bash
set -e

# VPN Client Config Builder: Generate client key, CSR, send to CA, retrieve signed certs, build .ovpn

EASYRSA_DIR="/etc/openvpn/easy-rsa-client"
PKI="$EASYRSA_DIR/pki"
OUTPUT_DIR="$EASYRSA_DIR/ovpn-configs"
CA_PATH="/etc/easy-rsa-ca"
CA_TA_KEY_PATH="/etc/easy-rsa-ca/ta.key"
CA_USER_HOME="/home/yc-user"

# Ensure Easy-RSA directory and PKI structure exist
if [ ! -d "$EASYRSA_DIR" ]; then
  echo "[+] Creating Easy-RSA working directory at $EASYRSA_DIR..."
  sudo mkdir -p "$EASYRSA_DIR"
  sudo cp -r /usr/share/easy-rsa/* "$EASYRSA_DIR"
  sudo chown -R $(whoami) "$EASYRSA_DIR"
fi

cd "$EASYRSA_DIR"
if [ ! -d "$PKI" ]; then
  echo "[+] Initializing PKI..."
  ./easyrsa init-pki
fi

# Prompt for input
read -p "[?] Enter client name (e.g., client1): " CLIENT_NAME
read -p "[?] Enter VPN server IP or hostname (e.g., vpn.example.com): " SERVER_ADDRESS
read -p "[?] Enter CA server SSH address (user@ip): " CA_SSH

# Generate client key and CSR
./easyrsa gen-req "$CLIENT_NAME" nopass

# Send CSR to CA user's home dir
scp "$PKI/reqs/${CLIENT_NAME}.req" "$CA_SSH:~/"

# Sign request on CA server using absolute path
ssh "$CA_SSH" "cd $CA_PATH && sudo ./easyrsa import-req $CA_USER_HOME/${CLIENT_NAME}.req ${CLIENT_NAME} && sudo ./easyrsa sign-req client ${CLIENT_NAME}"

# Retrieve signed cert and CA cert using sudo and redirect
mkdir -p "$PKI/issued"
ssh "$CA_SSH" "sudo cat $CA_PATH/pki/issued/${CLIENT_NAME}.crt" | tee "$PKI/issued/${CLIENT_NAME}.crt" > /dev/null
ssh "$CA_SSH" "sudo cat $CA_PATH/pki/ca.crt" > "$PKI/ca.crt"
ssh "$CA_SSH" "sudo cat $CA_TA_KEY_PATH" | tee "$EASYRSA_DIR/ta.key" > /dev/null

# Verify all required files
REQUIRED=(
  "$PKI/private/${CLIENT_NAME}.key"
  "$PKI/issued/${CLIENT_NAME}.crt"
  "$PKI/ca.crt"
  "$EASYRSA_DIR/ta.key"
)

for file in "${REQUIRED[@]}"; do
  if [ ! -f "$file" ]; then
    echo "Required file missing: $file"
    exit 1
  fi
done

# Create output directory
mkdir -p "$OUTPUT_DIR"
OVPN_FILE="$OUTPUT_DIR/${CLIENT_NAME}.ovpn"

# Build .ovpn file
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
$(awk '/BEGIN/,/END/' "$PKI/issued/${CLIENT_NAME}.crt")
</cert>

<key>
$(cat "$PKI/private/${CLIENT_NAME}.key")
</key>

<tls-auth>
$(cat "$EASYRSA_DIR/ta.key")
</tls-auth>
EOF

chmod 600 "$OVPN_FILE"
echo "OVPN file created: $OVPN_FILE"
