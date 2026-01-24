#!/bin/bash
# Initialize wmbusmeters configuration from examples if not exists

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
DATA_DIR="$ROOT_DIR/docker/wmbusmeters-data"

# Create directories
mkdir -p "$DATA_DIR/etc/wmbusmeters.d"
mkdir -p "$DATA_DIR/logs"

# Copy main config if not exists
if [[ ! -f "$DATA_DIR/etc/wmbusmeters.conf" ]]; then
    echo "Creating wmbusmeters.conf from example..."
    cp "$ROOT_DIR/config-examples/wmbusmeters.conf" "$DATA_DIR/etc/wmbusmeters.conf"
fi

# Copy meter configs if directory is empty
if [[ -z "$(ls -A "$DATA_DIR/etc/wmbusmeters.d/" 2>/dev/null)" ]]; then
    echo "Creating meter configs from examples..."
    cp "$ROOT_DIR/config-examples/meters/"* "$DATA_DIR/etc/wmbusmeters.d/"
fi

echo "Configuration initialized in $DATA_DIR"
