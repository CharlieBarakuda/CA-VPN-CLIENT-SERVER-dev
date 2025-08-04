#!/bin/bash
set -e

SCRIPT_DIR="$(dirname "$0")/data"

while true; do
  clear
  echo "============================="
  echo " Action Menu "
  echo "============================="
  echo "1) Add CA SSH key"
  echo "2) Install VPN DebPacket"
  echo "3) Exit"
  echo "-----------------------------"
  read -p "Choose an option [1-3]: " choice

  case "$choice" in
    1)
      echo "[+] Running AddClientSshKey.sh..."
      sudo bash "$SCRIPT_DIR/AddClientSshKey.sh"
      read -p "Press Enter to return to menu..."
      ;;
    2)

        echo "[+] Running install-vpn-server.sh..."
      sudo bash "$SCRIPT_DIR/install-vpn-server.sh"
      read -p "Press Enter to return to menu..."
      ;;

    3)
      echo "Exiting."
      exit 0
      ;;
    *)
      echo "Invalid option. Try again."
      sleep 1
      ;;
  esac

done
