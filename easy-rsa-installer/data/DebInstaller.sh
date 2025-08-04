#!/bin/bash
set -e

echo ""
echo "Running Easy-RSA Installer (Debian)"
echo ""

# Function to check and install a package if it's not installed
install_if_missing() {
  local pkg="$1"
  if dpkg -s "$pkg" &>/dev/null; then
    echo "$pkg is already installed."
  else
    echo "$pkg is not installed. Installing..."
    sudo apt install -y "$pkg"
  fi
}

# Update package list
sudo apt update

# Check and install required packages
install_if_missing easy-rsa
install_if_missing iptables-persistent

# Install .deb package (unchanged as requested)
sudo dpkg -i ./easy-rsa-deb.deb

echo ""
echo "Installation complete!"
