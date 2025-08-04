#!/bin/bash
set -e

SCRIPT_DIR="$(dirname "$0")/data"

while true; do
  clear
  echo "============================="
  echo " Action Menu "
  echo "============================="
  echo "1) Create or View SSH key"
  echo "2) Run Easy-RSA deb installer"
  echo "3) Generate Server Key & Certification Files"
  echo "4) Create & transfer all Keys to the VPN Server"
  echo "5) Add Client SSH key"
  echo "6) Generate Client Key & Certification Files"
  echo "7) Generate OVPN File for Client"
  echo "8) Exit"
  echo "-----------------------------"
  read -p "Choose an option [1-8]: " choice

  case "$choice" in
    1)
      echo "[+] Running CreateSshAccess.sh..."
      sudo bash "$SCRIPT_DIR/CreateSshAccess.sh"
      read -p "Press Enter to return to menu..."
      ;;
    2)
      echo "[+] Running DebInstaller.sh..."
      sudo bash "$SCRIPT_DIR/DebInstaller.sh"
      read -p "Press Enter to return to menu..."
      ;;
    3)
      echo "[+] Running ServerKey&CertGeneration.sh..."
      sudo bash "$SCRIPT_DIR/ServerKey&CertGeneration.sh"
      read -p "Press Enter to return to menu..."
      ;;
    4)
      echo "[+] Running CreateTa&TransferFiles.sh..."
      sudo bash "$SCRIPT_DIR/CreateTa&TransferFiles.sh"
      read -p "Press Enter to return to menu..."
      ;;
    5)
      echo "[+] Running AddClientSshKey.sh..."
      sudo bash "$SCRIPT_DIR/AddClientSshKey.sh"
      read -p "Press Enter to return to menu..."
      ;;
    6)
      echo "[+] Running GenerateClientKey.sh..."
      sudo bash "$SCRIPT_DIR/GenerateClientKey.sh"
      read -p "Press Enter to return to menu..."
      ;;
    7)
      echo "[+] Running GenerateClientOvpn.sh..."
      sudo bash "$SCRIPT_DIR/GenerateClientOvpn.sh"
      read -p "Press Enter to return to menu..."
      ;;
    8)
      echo "Exiting."
      exit 0
      ;;
    *)
      echo "Invalid option. Try again."
      sleep 1
      ;;
  esac

done
