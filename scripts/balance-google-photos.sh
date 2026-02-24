#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

[[ $# -eq 2 ]] || fatal "Usage: balance-google-photos.sh <extracted_dir> <balanced_dir>"

EXTRACTED="$1"
OUTPUT="$2"
PHOTOS_DIR="$EXTRACTED/Takeout/Google Photos"

[[ -d "$PHOTOS_DIR" ]] || fatal "Google Photos directory not found: $PHOTOS_DIR"
mkdir -p "$OUTPUT"

require_cmd google-photo-balancer

info "Balancing Google Photos Takeout"
info "Input : $PHOTOS_DIR"
info "Output: $OUTPUT"

google-photo-balancer \
  -i "$PHOTOS_DIR" \
  -o "$OUTPUT" 2>&1 \
  --log-level DEBUG \
  --preserve-dirs \
  | tee -a "/data/photo-pipeline/work/log/processing.log" 
  

if [[ ${PIPESTATUS[0]} -eq 0 ]]; then
  success "Balancing completed successfully"
else
  log_error "Balancing completed with errors (see $OUTPUT/processing.log)"
fi
