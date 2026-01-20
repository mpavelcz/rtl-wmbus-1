#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

# Stop other RTL-SDR consumers first to free the device.
docker compose stop wmbusmeters >/dev/null 2>&1 || true

# Start rtl_433 and follow logs.
docker compose up -d rtl_433
exec docker compose logs -f rtl_433
