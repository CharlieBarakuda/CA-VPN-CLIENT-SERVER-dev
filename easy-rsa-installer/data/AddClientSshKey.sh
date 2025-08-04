#!/bin/bash
set -e

echo "======================================"
echo " Add SSH Public Key to authorized_keys"
echo "======================================"

# Prompt for username
read -p "[?] Enter the username to add key for (e.g., yc-user): " TARGET_USER

# Prompt for public key (or paste from clipboard)
echo ""
echo "Paste the client's public SSH key below, then press Enter followed by Ctrl+D:"
CLIENT_KEY=$(</dev/stdin)

if [[ -z "$CLIENT_KEY" ]]; then
  echo "No key provided. Aborting."
  exit 1
fi

# Determine target home directory
TARGET_HOME=$(eval echo "~$TARGET_USER")
AUTHORIZED_KEYS="$TARGET_HOME/.ssh/authorized_keys"

# Ensure .ssh directory and permissions
sudo mkdir -p "$TARGET_HOME/.ssh"
sudo touch "$AUTHORIZED_KEYS"
sudo chmod 700 "$TARGET_HOME/.ssh"
sudo chmod 600 "$AUTHORIZED_KEYS"
sudo chown -R "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.ssh"

# Append key if not already present
if grep -qF "$CLIENT_KEY" "$AUTHORIZED_KEYS"; then
  echo "Key already exists in $AUTHORIZED_KEYS"
else
  echo "$CLIENT_KEY" | sudo tee -a "$AUTHORIZED_KEYS" > /dev/null
  echo "Key added to $AUTHORIZED_KEYS"
fi
