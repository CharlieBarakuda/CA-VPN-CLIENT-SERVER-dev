#!/bin/bash
set -e

SCRIPT_DIR="$(dirname "$0")/data"

while true; do
  clear
  echo "============================="
  echo " VPN Client Installer Menu "
  echo "============================="
  echo "1) Install Dependencies"
  echo "2) Create or view SSH Key"
  echo "3) Build Client OVPN File"
  echo "4) Enable VPN on Boot"
  echo "5) Exit"
  echo "-----------------------------"
  read -p "Choose an option [1-5]: " choice

  case "$choice" in
    1)
      echo "[+] Running InstallDependencies.sh..."
      sudo bash "$SCRIPT_DIR/InstallDependencies.sh"
      read -p "Press Enter to return to menu..."
      ;;
    2)
      echo "[+] Running CreateSshAccess.sh..."
      bash "$SCRIPT_DIR/CreateSshAccess.sh"
      read -p "Press Enter to return to menu..."
      ;;
    3)
      echo "[+] Running BuildClientOVPN.sh..."
      sudo bash "$SCRIPT_DIR/BuildClientOVPN.sh"
      read -p "Press Enter to return to menu..."
      ;;
    4)
      echo "[+] Running EnableVpnOnBoot.sh..."
      sudo bash "$SCRIPT_DIR/EnableVpnOnBoot.sh"
      read -p "Press Enter to return to menu..."
      ;;
    5)
      echo "Exiting."
      exit 0
      ;;
    *)
      echo "Invalid option. Try again."
      sleep 1
      ;;
  esac

done
