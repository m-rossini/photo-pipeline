#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

if [[ $# -ne 3 ]]; then
    log_error "Usage: $0 <takeout_tgz_dir> <extracted_dir> <balanced_dir>"
    exit 1
fi

#/data/photo-pipeline/sources/google/takeout_zips
TAKEOUT_DIR="$1"
#/data/photo-pipeline/sources/google/extracted/Takeout
EXTRACTED_DIR="$2"
#/data/photo-pipeline/work/google/balanced
BALANCED_DIR="$3"


info "Starting Google Photos pipeline"

info "Step 1: Extracting Google Takeout archives"
"$SCRIPT_DIR/extract-google-takeout.sh" "$TAKEOUT_DIR" "$EXTRACTED_DIR"

info "Step 2: Balancing Google Photos Takeout "
"$SCRIPT_DIR/balance-google-photos.sh" "$EXTRACTED_DIR" "$BALANCED_DIR"

success "Google Photos pipeline completed successfully"