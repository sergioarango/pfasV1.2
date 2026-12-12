# ESP32 Motor Control GUI - Installation Guide

This folder contains a desktop GUI and serial communication layer to control the ESP32 motor firmware using buttons.

The GUI supports:

- X/Z axis movement and vial routing
- Rotator RPM control (DRV8871)
- Rotator stop
- Emergency stop for all motors (rotator + axis motors)

## Files in this folder

- `esp32_control_gui.py` - Button-based desktop interface
- `esp32com.py` - Serial communication and fast command interface
- `install_windows.bat` - One-click Windows installer
- `uninstall_windows.bat` - One-click Windows uninstall helper
- `start_gui.bat` - Launch script for the GUI
- `install_raspberry_pi.sh` - Raspberry Pi OS installer
- `start_gui_raspberry_pi.sh` - Raspberry Pi OS GUI launcher
- `detect_esp32_port.py` - Helper that auto-detects COM port and updates env file
- `requirements.txt` - Python dependency list

## Windows requirements

- Windows 10/11
- USB connection to ESP32
- Arduino Serial Monitor closed while using this app

## Raspberry Pi OS installation using a USB drive

This installs the **ESP32 motor control GUI**, not Raspberry Pi OS or the
ESP32 firmware. You need Raspberry Pi OS with a desktop, Python 3.10 or newer,
an internet connection for installation, and an account with `sudo` access.
The ESP32 must already have the controller firmware flashed.

1. On the computer with the project, copy the project folder to a USB drive.
   Keep `backEnd/ESP32/Com` and `env` in their original locations relative to
   the project root. Do not copy `.venv`, `.venv-pi`, or `__pycache__` folders;
   environments created on another computer cannot be reused on the Pi.
   The `env/.env` file may contain local settings; only transfer it if appropriate.
2. Eject the drive, connect it to the Pi, and use the file manager to copy the
   project folder to your home directory. The instructions below assume the
   copied folder is named `pfasV1.2`. Run from the Pi's local copy, not the USB
   drive, so it remains available after the drive is removed.
3. Open a terminal on the Pi and run:

   ```bash
   cd "$HOME/pfasV1.2/backEnd/ESP32/Com"
   bash install_raspberry_pi.sh
   ```

   Enter your password when prompted. The installer uses `apt` to install
   Python, virtual-environment support, and Tkinter, then installs the Python
   requirements into `.venv-pi`. It does not change `env/.env`.
4. Connect the flashed ESP32 by USB. Close the Arduino Serial Monitor and run:

   ```bash
   .venv-pi/bin/python detect_esp32_port.py
   ```

   This **overwrites** `MOTOR_PORT` and `MOTOR_BAUD` in the copied project's
   `env/.env`. Check the selected port if more than one device is listed. If
   detection fails or chooses the wrong device, edit that file manually; a Pi
   port is typically `/dev/ttyUSB0` or `/dev/ttyACM0`, not a Windows `COM` port.
   Use `ls /dev/ttyUSB* /dev/ttyACM*` to help identify the port; a missing
   pattern may produce a harmless error.
5. If the serial port cannot be opened because of permissions, add your account
   to the port's group (commonly `dialout` on Raspberry Pi OS):

   ```bash
   ls -l /dev/ttyUSB0  # substitute your actual port
   sudo usermod -aG dialout "$USER"
   ```

   If the group shown by `ls -l` is not `dialout`, use that group name instead.
   Log out and back in (or reboot) for the group membership to take effect.
6. From a terminal in the Pi desktop, start the GUI:

   ```bash
   cd "$HOME/pfasV1.2/backEnd/ESP32/Com"
   bash start_gui_raspberry_pi.sh
   ```

For later use, repeat step 6; reinstall only when needed. The USB drive is no
longer required. If the port changes, rerun the detector or update `env/.env`.
Installation requires internet access; the USB drive supplies the project
files, not the Raspberry Pi OS packages or Python dependencies.

## Windows quick install (recommended)

1. Open this folder: `backEnd/ESP32/Com`
2. Double-click `install_windows.bat`
3. Wait until the installer finishes
4. Use the Desktop icon `PFAS ESP32 Control`

## What the Windows installer does

`install_windows.bat` performs these steps:

1. Checks if Python exists
2. If Python is missing, tries to install Python automatically with `winget`
3. Creates a local virtual environment in `.venv`
4. Installs required libraries from `requirements.txt`
5. Runs COM auto-detection with `detect_esp32_port.py`
6. Writes/updates `MOTOR_PORT` and `MOTOR_BAUD` in `env/.env`
7. Creates Desktop shortcut `PFAS ESP32 Control`

## Environment configuration

The app reads serial settings from:

- `env/.env`

Expected values:

```env
MOTOR_PORT=COM6
MOTOR_BAUD=115200
```

If auto-detection picks the wrong port, edit `MOTOR_PORT` manually.

## Windows manual installation (alternative)

Use this only if you do not want to run the batch installer.

1. Open a terminal in `backEnd/ESP32/Com`
2. Create venv:

```powershell
python -m venv .venv
```

3. Activate venv:

```powershell
.venv\Scripts\activate
```

4. Install dependencies:

```powershell
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

5. Run port detector:

```powershell
python detect_esp32_port.py
```

6. Start GUI:

```powershell
python esp32_control_gui.py
```

## First run test

After GUI opens:

1. Click `Connect`
2. Click `HOME_POSITION`
3. Click `Go Vial 1`
4. Check the response log for ACK/completion lines

## New rotator and safety controls

The GUI includes a **Rotator / Safety** panel with:

- `RPM (500-800)` input
- Direction selector: `CLOCK` or `UCLOCK`
- `Start Rotator` button
- `Stop Rotator` button
- `EMERGENCY STOP` button
- `Clear Emergency` button

### GUI usage flow

1. Click `Connect`
2. Enter RPM in the range `500` to `800`
3. Select direction `CLOCK` or `UCLOCK`
4. Click `Start Rotator`
5. Click `Stop Rotator` when needed
6. If immediate halt is required, click `EMERGENCY STOP`
7. Before resuming commands, click `Clear Emergency`

## Serial commands for new features

These commands are supported by current firmware:

```text
ROTATE_CLOCK <rpm>
ROTATE_UCLOCK <rpm>
STOP_ROTATOR

EMERGENCY_STOP
ESTOP
STOP_ALL

CLEAR_EMERGENCY
RESET_ESTOP
```

Notes:

- `<rpm>` must be between `500` and `800`
- While emergency lock is active, firmware rejects normal motion/rotator commands
- Send `CLEAR_EMERGENCY` to unlock operation

## Python API additions in esp32com.py

`MotorsCom` now includes:

- `rotate_clock(rpm)`
- `rotate_uclock(rpm)`
- `stop_rotator()`
- `stop_all()` -> sends `EMERGENCY_STOP`
- `clear_emergency()` -> sends `CLEAR_EMERGENCY`

`FastMotorInterface` now includes:

- `rotate_clock(rpm)`
- `rotate_uclock(rpm)`
- `stop_rotator()`
- `emergency_stop()`
- `clear_emergency()`

### Python example

```python
from esp32com import FastMotorInterface

with FastMotorInterface(verbose=True) as machine:
	machine.rotate_clock(650)
	machine.stop_rotator()

	machine.emergency_stop()
	machine.clear_emergency()
```

## Troubleshooting

### Python not found

- Install Python 3.10+ manually from: https://www.python.org/downloads/
- Re-run `install_windows.bat`

### Port busy / cannot open COM port

- Close Arduino Serial Monitor
- Close any other serial tool using the same COM port
- Reconnect USB cable and retry

### Wrong COM port selected

- Open `env/.env`
- Set correct port manually, for example:

```env
MOTOR_PORT=COM6
MOTOR_BAUD=115200
```

### GUI starts but no motor movement

- Verify firmware is flashed on ESP32
- Verify motor drivers and power wiring
- Test from GUI with `HOME_POSITION` first

## Running in daily use

After initial installation, use:

- Desktop icon: `PFAS ESP32 Control`
- `start_gui.bat`

No need to reinstall unless dependencies or Python environment changed.

## Windows uninstall process

You can remove the local app setup without deleting project source code.

### Quick uninstall (recommended)

1. Open this folder: `backEnd/ESP32/Com`
2. Double-click `uninstall_windows.bat`
3. Wait until uninstall finishes

`uninstall_windows.bat` does:

1. Removes Desktop shortcut `PFAS ESP32 Control`
2. Removes local virtual environment `.venv`
3. Keeps your source files and `env/.env`

### What is not removed

- System Python installation
- Project source files (`esp32_control_gui.py`, `esp32com.py`, etc.)
- `env/.env` configuration file

### Full manual cleanup (optional)

If you want to completely remove all local artifacts from this module:

1. Delete folder `backEnd/ESP32/Com/.venv` if it still exists
2. Delete Desktop shortcut `PFAS ESP32 Control`
3. Optionally delete `backEnd/ESP32/Com/__pycache__`
