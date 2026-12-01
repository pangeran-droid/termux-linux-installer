# shellcheck shell=bash
# Checking for the Termux environment and host-side dependencies.

require_termux() {
  if [[ -z "${PREFIX:-}" || ! -d "$PREFIX" ]]; then
    die "This script is intended to be run only within Termux."
  fi
}

install_termux_deps() {
  log_info "Updating Termux packages..."
  pkg update -y  || die "Failed to update Termux packages. Check your internet connection or Termux mirrors."
  pkg upgrade -y || die "Failed to upgrade Termux packages."

  local p
  for p in proot-distro curl; do
    if ! command -v "$p" >/dev/null 2>&1; then
      log_info "Installing '$p'..."
      pkg install -y "$p" || die "Failed to install '$p'."
    fi
  done
}
