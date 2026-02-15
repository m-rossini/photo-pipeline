#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

[[ $# -eq 2 ]] || fatal "Usage: balance-google-photos.sh <extracted_dir> <balanced_dir>"

EXTRACTED="$1"
OUTPUT="$2"
PHOTOS_DIR="$EXTRACTED/Takeout/Google Photos"

[[ -d "$PHOTOS_DIR" ]] || fatal "Google Photos directory not found: $PHOTOS_DIR"
mkdir -p "$OUTPUT"

require_cmd google-photos-takeout-helper

info "Balancing Google Photos Takeout"
info "Input : $PHOTOS_DIR"
info "Output: $OUTPUT"
info "Albums preserved, files copied"

google-photos-takeout-helper \
  --input  "$PHOTOS_DIR" \
  --output "$OUTPUT" \
  --albums \
  --copy

success "Balancing completed"
