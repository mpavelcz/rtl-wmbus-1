#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

usage() {
  echo "Usage: $0 {wmbusmeters|rtl_433} [--no-follow]" >&2
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

SERVICE="$1"
shift

FOLLOW=true
if [[ "${1:-}" == "--no-follow" ]]; then
  FOLLOW=false
fi

case "$SERVICE" in
  wmbusmeters|rtl_433) ;;
  *)
    usage
    exit 1
    ;;
 esac

OTHER="wmbusmeters"
if [[ "$SERVICE" == "wmbusmeters" ]]; then
  OTHER="rtl_433"
fi

# Stop other RTL-SDR consumers first to free the device.
docker compose stop "$OTHER" >/dev/null 2>&1 || true

# Start the requested service.
docker compose up -d "$SERVICE"

# Remember the last active service for autostart.
echo "$SERVICE" > "$ROOT_DIR/.sdr_active"

if [[ "$FOLLOW" == "true" ]]; then
  exec docker compose logs -f "$SERVICE"
fi
