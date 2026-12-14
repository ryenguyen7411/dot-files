#!/usr/bin/env bash
# Skip adb pair entirely: plug the phone in via USB, accept the debugging
# prompt, run this. It flips the device into TCP mode and connects over Wi-Fi.
# Note: adb tcpip mode resets on phone reboot — rerun after a restart.
set -eu

IP="${1:-}"
if [[ -z "$IP" ]]; then
  read -r -p "Phone IP: " IP
fi

adb wait-for-device
adb devices -l | grep -q 'device ' || {
  echo "✗ Accept the USB debugging prompt on the phone, then re-run."
  exit 1
}

adb tcpip 5555
sleep 2
adb connect "$IP:5555"
adb devices -l
