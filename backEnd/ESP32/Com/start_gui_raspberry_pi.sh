#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

if [ ! -x ".venv-pi/bin/python" ]; then
    echo "Raspberry Pi virtual environment not found. Run bash install_raspberry_pi.sh first." >&2
    exit 1
fi

exec .venv-pi/bin/python esp32_control_gui.py
