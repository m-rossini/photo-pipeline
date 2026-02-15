#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

if [[ $# -ne 3 ]]; then
    error "Usage: $0 <takeout_tgz_dir> <extracted_dir> <balanced_dir>"
    exit 1
fi

TAKEOUT_DIR="$1"
EXTRACTED_DIR="$2"
BALANCED_DIR="$3"

info "Starting Google Photos pipeline"

info "Step 1: Extracting Google Takeout archives"
"$SCRIPT_DIR/extract-takeout.sh" "$TAKEOUT_DIR" "$EXTRACTED_DIR"

info "Step 2: Balancing Google Photos Takeout (preserve albums)"
"$SCRIPT_DIR/balance-google-photos.sh" "$EXTRACTED_DIR" "$BALANCED_DIR"

success "Google Photos pipeline completed successfully"