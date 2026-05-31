#!/usr/bin/env bash
# 01-collect-images.sh — pull container images on the connected host and save
# them as tarballs for transfer into the air-gapped network.
#
# Usage: ./01-collect-images.sh config/images.txt ./bundle/images
set -euo pipefail

IMAGES_FILE="${1:?Usage: $0 <images.txt> <output-dir>}"
OUT_DIR="${2:?Usage: $0 <images.txt> <output-dir>}"

mkdir -p "$OUT_DIR"

# Skip blank lines and comments.
grep -vE '^\s*(#|$)' "$IMAGES_FILE" | while read -r image; do
  echo ">> Pulling $image"
  docker pull "$image"

  # Derive a filesystem-safe filename from the image reference.
  safe_name=$(echo "$image" | tr '/:' '__')
  echo ">> Saving $image -> $OUT_DIR/${safe_name}.tar"
  docker save "$image" -o "$OUT_DIR/${safe_name}.tar"
done

echo ">> Generating checksums"
( cd "$OUT_DIR" && sha256sum ./*.tar > images.sha256 )

echo "Done. Images saved to $OUT_DIR"
