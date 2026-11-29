#!/usr/bin/env bash
set -euo pipefail
version=2.44.1
checksum=a2e905fb68446e9bb4008cdfe2e13e3f176d0cbcca828b71770f8e53fca91b73
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl --fail --location --silent --show-error --retry 3 --proto '=https' \
  "https://github.com/yonaskolb/XcodeGen/releases/download/$version/xcodegen.zip" \
  --output "$tmp/xcodegen.zip"
printf '%s  %s\n' "$checksum" "$tmp/xcodegen.zip" | shasum -a 256 -c -
unzip -q "$tmp/xcodegen.zip" -d "$tmp/dist"
binary="$(find "$tmp/dist" -type f -path '*/bin/xcodegen' -print -quit)"
if [ -z "$binary" ]; then echo "XcodeGen executable missing in release" >&2; exit 1; fi
chmod +x "$binary"
"$binary" --version
cd "$(dirname "$0")/../native-ios"
"$binary" generate
