#!/usr/bin/env bash
set -euo pipefail

ID="irmb_red_protocol"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
TARGET="$DATA_HOME/kwin/tabbox/$ID"

if [[ -d "$TARGET" ]]; then
  rm -rf -- "$TARGET"
  echo "Removed: $TARGET"
else
  echo "Not installed: $TARGET"
fi
