#!/bin/bash
set -e

# Paths
EASYRSA_DIR="/etc/easy-rsa-ca"
PKI="$EASYRSA_DIR/pki"

echo "------------------------------------"
echo " Easy-RSA Client Certificate Script "
echo "------------------------------------"

# Ask for client name
read -p "[?] Enter client name (e.g., client1): " CLIENT_NAME

cd "$EASYRSA_DIR"

# Generate client private key and CSR
echo "[+] Generating key and CSR for $CLIENT_NAME..."
./easyrsa gen-req "$CLIENT_NAME" nopass

# Sign the CSR to create the client certificate
echo "[+] Signing the client certificate..."
./easyrsa sign-req client "$CLIENT_NAME"

# Output summary
echo ""
echo "Client certificate and key generated:"
echo "  - Cert:  $PKI/issued/${CLIENT_NAME}.crt"
echo "  - Key:   $PKI/private/${CLIENT_NAME}.key"
