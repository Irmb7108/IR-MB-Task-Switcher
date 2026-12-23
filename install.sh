#!/usr/bin/env bash
# IR-MB // TASK SWITCHER
# KDE Plasma 6 KWin Window Switcher Installer

set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ID="irmb_red_protocol"
PACKAGE="$ROOT/package"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
TARGET="$DATA_HOME/kwin/tabbox/$ID"

RED='\033[1;31m'
CYAN='\033[1;36m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RESET='\033[0m'

if ((EUID == 0)); then
  echo -e "${RED}Do not run this installer as root.${RESET}"
  exit 1
fi

for file in metadata.json contents/ui/main.qml; do
  if [[ ! -f "$PACKAGE/$file" ]]; then
    echo -e "${RED}Missing file: $file${RESET}"
    exit 1
  fi
done

if [[ -d "$TARGET" ]]; then
  echo -e "${YELLOW}Existing installation detected.${RESET}"
  read -rp "Upgrade IR-MB Task Switcher? [Y/n]: " answer
  answer="${answer:-Y}"

  if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 0
  fi

  BACKUP_ROOT="$HOME/.local/state/irmb-task-switcher/backups"
  mkdir -p "$BACKUP_ROOT"
  BACKUP="$(mktemp -d "$BACKUP_ROOT/backup-XXXXXXXX")"
  cp -a "$TARGET" "$BACKUP/"
  echo -e "${GREEN}Backup: $BACKUP${RESET}"
  rm -rf -- "$TARGET"
fi

mkdir -p "$(dirname -- "$TARGET")"
cp -a "$PACKAGE" "$TARGET"

echo
echo -e "${GREEN}✔ IR-MB Task Switcher installed successfully.${RESET}"
echo
echo "Open System Settings → Window Management → Task Switcher"
echo "Select: IR-MB Red Protocol"
echo
echo -e "${CYAN}Hello, friend.${RESET}"
