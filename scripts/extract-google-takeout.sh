#!/usr/bin/env bash
set -euo pipefail

SRC_DIR="${1:?Source directory required}"
DEST_DIR="${2:?Destination directory required}"

# load shared functions
source "$(dirname "$0")/lib.sh"

# extract files
extract_files "$SRC_DIR" "$DEST_DIR"
