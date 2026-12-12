#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this installer as your normal user, not with sudo." >&2
    exit 1
fi

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

echo "Installing Raspberry Pi OS packages (sudo password may be required)..."
sudo apt-get update
sudo apt-get install -y python3 python3-venv python3-tk

python3 -c 'import sys; sys.exit("Python 3.10 or newer is required.") if sys.version_info < (3, 10) else None'

echo "Creating Raspberry Pi virtual environment..."
if [ ! -x ".venv-pi/bin/python" ]; then
    python3 -m venv .venv-pi
fi

echo "Installing Python dependencies..."
.venv-pi/bin/python -m pip install -r requirements.txt

echo
echo "Installation complete. Configure the ESP32 serial port before connecting."
echo "See README.md for USB transfer, port configuration, and serial permissions."
echo "Start the application with: bash start_gui_raspberry_pi.sh"
