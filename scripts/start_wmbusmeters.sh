#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

# Stop other RTL-SDR consumers first to free the device.
docker compose stop rtl_433 >/dev/null 2>&1 || true

# Start wmbusmeters and follow logs.
docker compose up -d wmbusmeters
exec docker compose logs -f wmbusmeters
