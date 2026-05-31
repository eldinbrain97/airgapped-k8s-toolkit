#!/usr/bin/env bash
# 03-bundle.sh — package the collected images, binaries, charts and config into
# a single checksummed transfer artifact for the air gap.
#
# Usage: ./03-bundle.sh ./bundle airgap-k8s-bundle.tar.gz
set -euo pipefail

BUNDLE_DIR="${1:?Usage: $0 <bundle-dir> <output-tarball>}"
OUTPUT="${2:?Usage: $0 <bundle-dir> <output-tarball>}"

echo ">> Creating bundle: $OUTPUT"
tar -czf "$OUTPUT" -C "$BUNDLE_DIR" .

echo ">> Writing checksum: ${OUTPUT}.sha256"
sha256sum "$OUTPUT" > "${OUTPUT}.sha256"

echo "Done. Transfer these two files across the air gap:"
echo "  - $OUTPUT"
echo "  - ${OUTPUT}.sha256"
