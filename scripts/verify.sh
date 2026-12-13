#!/usr/bin/env bash
# Reproducible read-only forensic audit script for metadata cleaners.
# Checks a file with ExifTool, c2patool, Apple sips (macOS), and raw-byte PDF leak scan.
# Usage: ./scripts/verify.sh <path-to-file>
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <file>" >&2
  exit 1
fi

TARGET="$1"
if [ ! -f "$TARGET" ]; then
  echo "Error: file not found: $TARGET" >&2
  exit 1
fi

echo "=== File ==="
ls -lh "$TARGET"
shasum -a 256 "$TARGET"

echo ""
echo "=== ExifTool (read-only metadata inspection) ==="
if command -v exiftool >/dev/null 2>&1; then
  exiftool -G1 -s -a -u --File:all --System:all --ExifTool:all "$TARGET" || true
else
  echo "exiftool not installed (brew install exiftool / apt install libimage-exiftool-perl)"
fi

echo ""
echo "=== C2PA Content Credentials (c2patool) ==="
if command -v c2patool >/dev/null 2>&1; then
  c2patool "$TARGET" 2>&1 || true
else
  echo "c2patool not installed (cargo install c2patool)"
fi

if [[ "$TARGET" == *.pdf ]]; then
  echo ""
  echo "=== PDF Raw-Byte Residual Leak Check ==="
  grep -aEo '(Author|Creator|Producer|x:xmpmeta|pdf:Producer|dc:creator|@example\.com|MetadataCleaner)' "$TARGET" | sort -u || echo "0 residual metadata markers found in raw PDF bytes."
fi

if command -v sips >/dev/null 2>&1 && [[ "$TARGET" =~ \.(jpg|jpeg|png|webp|heic|heif)$ ]]; then
  echo ""
  echo "=== macOS sips Pixel & ICC Color Profile Check ==="
  sips -g pixelWidth -g pixelHeight -g profile "$TARGET" 2>&1 || true
fi
