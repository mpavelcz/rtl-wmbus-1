#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

DEFAULT_SERVICE="${SDR_DEFAULT:-wmbusmeters}"
SERVICE="$DEFAULT_SERVICE"

if [[ -f "$ROOT_DIR/.sdr_active" ]]; then
  SERVICE="$(cat "$ROOT_DIR/.sdr_active")"
fi

exec "$ROOT_DIR/scripts/sdr_switch.sh" "$SERVICE" --no-follow
