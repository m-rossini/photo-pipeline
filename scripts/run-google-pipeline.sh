#!/usr/bin/env bash
set -euo pipefail

DATA_DIR="${DATA_DIR:-/data/photo-pipeline}"
SRC_ZIP="$DATA_DIR/sources/google/takeout_zips"
EXTRACT_DIR="$DATA_DIR/sources/google/extracted"

echo "Running Google Takeout extraction..."
/app/scripts/extract-google-takeout.sh "$SRC_ZIP" "$EXTRACT_DIR"
echo "Extraction finished."
