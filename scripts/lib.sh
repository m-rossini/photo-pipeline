#!/usr/bin/env bash
set -euo pipefail

# ========= Colors =========
RESET="\033[0m"
WHITE="\033[97m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"

info()    { echo -e "${WHITE}$*${RESET}"; }
success() { echo -e "${GREEN}$*${RESET}"; }
warning() { echo -e "${YELLOW}$*${RESET}"; }
log_error()   { echo -e "${RED}$*${RESET}" >&2; }

fatal() {
  log_error "FATAL: $*"
  exit 1
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || fatal "Missing required command: $1"
}
