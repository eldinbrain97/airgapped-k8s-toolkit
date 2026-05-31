#!/usr/bin/env bash
# 04-load-images.sh — on the AIR-GAPPED host: load saved image tarballs and push
# them into the local offline registry so all nodes can pull without internet.
#
# Usage: REGISTRY=registry.local:5000 ./04-load-images.sh ./bundle/images
set -euo pipefail

IMAGES_DIR="${1:?Usage: $0 <images-dir>}"
REGISTRY="${REGISTRY:-registry.local:5000}"

echo ">> Verifying image checksums"
( cd "$IMAGES_DIR" && sha256sum -c images.sha256 )

for tar in "$IMAGES_DIR"/*.tar; do
  echo ">> Loading $tar"
  loaded=$(docker load -i "$tar" | sed -n 's/^Loaded image: //p')

  for ref in $loaded; do
    # Re-tag into the local registry, preserving repo path + tag.
    new_ref="${REGISTRY}/${ref#*/}"
    echo ">> Tagging $ref -> $new_ref"
    docker tag "$ref" "$new_ref"
    echo ">> Pushing $new_ref"
    docker push "$new_ref"
  done
done

echo "Done. Images available at $REGISTRY"
