#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

[[ $# -eq 2 ]] || fatal "Usage: extract-takeout.sh <takeout_zip_dir> <output_dir>"

SRC_DIR="$1"
OUT_DIR="$2"

[[ -d "$SRC_DIR" ]] || fatal "Source directory does not exist: $SRC_DIR"
mkdir -p "$OUT_DIR"

require_cmd unzip
require_cmd tar

info "Extracting Google Takeout archives"
info "Source : $SRC_DIR"
info "Target : $OUT_DIR"

shopt -s nullglob

for f in "$SRC_DIR"/*.zip; do
  info "Extracting ZIP: $(basename "$f")"
  unzip -qn -X "$f" -d "$OUT_DIR"
done

for f in "$SRC_DIR"/*.tgz; do
  info "Extracting TGZ: $(basename "$f")"
  tar -xzf "$f" -C "$OUT_DIR"
done

success "Extraction completed"
