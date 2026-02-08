#!/usr/bin/env bash
set -euo pipefail

# ===============================
# COLOR FUNCTIONS
# ===============================
COLOR_RESET="\033[0m"
COLOR_RED="\033[31m"
COLOR_GREEN="\033[32m"
COLOR_YELLOW="\033[33m"
COLOR_WHITE="\033[97m"

info()    { echo -e "${COLOR_WHITE}$1${COLOR_RESET}"; }
success() { echo -e "${COLOR_GREEN}$1${COLOR_RESET}"; }
warning() { echo -e "${COLOR_YELLOW}$1${COLOR_RESET}"; }
error()   { echo -e "${COLOR_RED}$1${COLOR_RESET}"; }

# ===============================
# FILE EXTRACTION FUNCTION
# ===============================
extract_files() {
    local SRC_DIR="$1"
    local DEST_DIR="$2"

    mkdir -p "$DEST_DIR"

    info "Extracting ZIP files from $SRC_DIR ..."
    for f in "$SRC_DIR"/*.zip; do
        [ -f "$f" ] || continue
        info "Unzipping $f ..."
        unzip -qn "$f" -d "$DEST_DIR" || error "Failed to unzip $f"
    done

    info "Extracting TGZ files from $SRC_DIR ..."
    for f in "$SRC_DIR"/*.tgz; do
        [ -f "$f" ] || continue
        info "Untarring $f ..."
        tar -xzf "$f" -C "$DEST_DIR" || error "Failed to untar $f"
    done

    success "Extraction complete!"
}
