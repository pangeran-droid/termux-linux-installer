# shellcheck shell=bash
# General functions: logging and error handling.

log_info() { echo -e "\033[1;34m[INFO]\033[0m $1"; }
log_ok()   { echo -e "\033[1;32m[OK]\033[0m $1"; }
log_warn() { echo -e "\033[1;33m[WARNING]\033[0m $1"; }
log_err()  { echo -e "\033[1;31m[ERROR]\033[0m $1" >&2; }

die() {
  log_err "$1"
  exit 1
}
