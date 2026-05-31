#!/usr/bin/env bash
# 02-collect-binaries.sh — download pinned binaries on the connected host.
#
# binaries.txt format:  name|url|sha256(optional)
# Usage: ./02-collect-binaries.sh config/binaries.txt ./bundle/bin
set -euo pipefail

BIN_FILE="${1:?Usage: $0 <binaries.txt> <output-dir>}"
OUT_DIR="${2:?Usage: $0 <binaries.txt> <output-dir>}"

mkdir -p "$OUT_DIR"

grep -vE '^\s*(#|$)' "$BIN_FILE" | while IFS='|' read -r name url sha; do
  name=$(echo "$name" | xargs)
  url=$(echo "$url" | xargs)
  sha=$(echo "${sha:-}" | xargs)

  dest="$OUT_DIR/$(basename "$url")"
  echo ">> Downloading $name from $url"
  curl -fsSL "$url" -o "$dest"

  if [[ -n "$sha" ]]; then
    echo ">> Verifying checksum for $name"
    echo "${sha}  ${dest}" | sha256sum -c -
  fi
done

echo ">> Generating checksums"
( cd "$OUT_DIR" && sha256sum ./* > binaries.sha256 2>/dev/null || true )

echo "Done. Binaries saved to $OUT_DIR"
