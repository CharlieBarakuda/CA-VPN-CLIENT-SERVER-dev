#!/bin/bash
set -e

# Define working directory
EASYRSA_DIR="/etc/easy-rsa-ca"
EASYRSA_PKI="$EASYRSA_DIR/pki"
export EASYRSA_BATCH=1

echo "------------------------------"
echo " Easy-RSA CA & Server Builder "
echo "------------------------------"
echo ""

# Ensure Easy-RSA is installed
if [ ! -x "$EASYRSA_DIR/easyrsa" ]; then
  echo "Error: Easy-RSA is not installed in $EASYRSA_DIR. Install it first."
  exit 1
fi

# Create working directory if it doesn't exist
mkdir -p "$EASYRSA_DIR"
cd "$EASYRSA_DIR"

# Initialize PKI
echo "[+] Initializing PKI in $EASYRSA_PKI..."
"$EASYRSA_DIR/easyrsa" init-pki

# Build CA
echo "[+] Building the Certificate Authority..."
"$EASYRSA_DIR/easyrsa" build-ca nopass

# Prompt for server name
read -p "[?] Enter a name for the VPN server (e.g., vpn-server): " SERVER_NAME

# Generate server private key and CSR
echo "[+] Generating key and CSR for server: $SERVER_NAME..."
"$EASYRSA_DIR/easyrsa" gen-req "$SERVER_NAME" nopass

# Sign the CSR to produce the server certificate
echo "[+] Signing server certificate..."
"$EASYRSA_DIR/easyrsa" sign-req server "$SERVER_NAME"

# Final output
echo ""
echo "CA and server cert/key created successfully."
echo "Files:"
echo "  - CA cert      : $EASYRSA_PKI/ca.crt"
echo "  - CA key       : $EASYRSA_PKI/private/ca.key"
echo "  - Server cert  : $EASYRSA_PKI/issued/${SERVER_NAME}.crt"
echo "  - Server key   : $EASYRSA_PKI/private/${SERVER_NAME}.key"
