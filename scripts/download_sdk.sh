#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <component> <url> <destination>" >&2
  echo "Supported component values: ble, cmd" >&2
}

if [[ $# -ne 3 ]]; then
  usage
  exit 1
fi

COMPONENT="$1"
URL="$2"
DEST="$3"

if [[ "$COMPONENT" != "ble" && "$COMPONENT" != "cmd" ]]; then
  usage
  exit 1
fi

mkdir -p "$DEST"
ARCHIVE_PATH="${DEST}/${COMPONENT}.archive"

echo "Downloading ${COMPONENT} payload from ${URL}..." >&2
curl -L --fail --show-error --output "$ARCHIVE_PATH" "$URL"

case "$URL" in
  *.tar.gz|*.tgz)
    tar -xzf "$ARCHIVE_PATH" -C "$DEST"
    ;;
  *.zip)
    unzip -q "$ARCHIVE_PATH" -d "$DEST"
    ;;
  *)
    echo "Unsupported archive format for ${URL}. Provide a .tar.gz or .zip file." >&2
    exit 1
    ;;

esac

echo "Downloaded and unpacked ${COMPONENT} into ${DEST}." >&2
