#!/usr/bin/env bash
# Pair a phone with adb over Wi-Fi.
# If pair keeps failing with "protocol fault: Undefined error: 0",
# use adb-wifi-usb.sh instead (plug in once, flip to TCP mode).
set -u

adb kill-server >/dev/null 2>&1
adb start-server

read -r -p "Phone IP: " IP
read -r -p "Pair port (from 'Pair device with pairing code'): " PAIR_PORT
read -r -p "6-digit pair code: " CODE

if ! nc -vz -w 3 "$IP" "$PAIR_PORT" 2>&1 | grep -q succeeded; then
  echo "✗ Can't reach $IP:$PAIR_PORT — check Wi-Fi / AP isolation."
  exit 1
fi

if ! adb pair "$IP:$PAIR_PORT" "$CODE"; then
  echo "Pair failed. Wiping adb keystore and retrying once with a fresh code."
  echo "On the phone: forget paired devices, toggle Wireless debugging off/on,"
  echo "then open 'Pair device with pairing code' again."
  adb kill-server
  rm -f ~/.android/adbkey ~/.android/adbkey.pub ~/.android/adbkey.enc
  rm -rf ~/.android/pki
  adb start-server
  read -r -p "New pair port: " PAIR_PORT
  read -r -p "New code: " CODE
  adb pair "$IP:$PAIR_PORT" "$CODE" || {
    echo "✗ Still failing. Fall back to USB: run adb-wifi-usb.sh"
    exit 1
  }
fi

read -r -p "Connect port (IP & Port on main Wireless debugging screen): " CONN_PORT
adb connect "$IP:$CONN_PORT"
adb devices -l
