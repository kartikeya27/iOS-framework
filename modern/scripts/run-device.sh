#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

: "${DEVICE_UDID:?A device UDID is required}"
export APPIUM_URL=http://127.0.0.1:4723
appium --address 127.0.0.1 --port 4723 > appium-ci.log 2>&1 &
server_pid=$!
record_pid=""
mkdir -p target/device-evidence
cleanup() {
  kill "$server_pid" 2>/dev/null || true
  if [ "${CI:-}" = true ]; then
    python3 -c 'import subprocess; subprocess.run(["xcrun","simctl","list","devices","booted","-j"], timeout=20)' > target/device-evidence/simulator-state.json 2>&1 || true
  fi
  if [ -n "$record_pid" ]; then
    kill -INT "$record_pid" 2>/dev/null || true
    wait "$record_pid" 2>/dev/null || true
  fi
}
trap cleanup EXIT
if [ "${CI:-}" = "true" ] && [ "${RECORD_DEVICE_VIDEO:-}" = "true" ] && [ "${COMMERCE_FIXTURE:-}" = "true" ]; then
  xcrun simctl io "$DEVICE_UDID" recordVideo target/device-evidence/session.mp4 > target/device-evidence/recording.log 2>&1 &
  record_pid=$!
fi
for attempt in $(seq 1 60); do
  if curl --fail --silent "$APPIUM_URL/status" >/dev/null; then
    if [ "${CI:-}" = true ]; then
      python3 -c 'import os,subprocess; subprocess.run(["xcrun","simctl","bootstatus",os.environ["DEVICE_UDID"],"-b"],check=True,timeout=240)'
      xcrun simctl spawn "$DEVICE_UDID" launchctl print system > target/device-evidence/simulator-launch-services.txt 2>&1 || true
    fi
    mvn -B -Pdevice verify
    exit
  fi
  kill -0 "$server_pid" || { echo "Appium stopped"; exit 1; }
  sleep 1
done
echo "Appium did not become ready" >&2
exit 1
