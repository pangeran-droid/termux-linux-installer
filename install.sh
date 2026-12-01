#!/usr/bin/env bash
# ==============================================================================
#  TERMUX LINUX INSTALLER
#  Install a Linux distro (CLI) on Android via Termux + proot-distro.
# ------------------------------------------------------------------------------
#  Usage:
#    bash install.sh              # interactive menu
#    bash install.sh ubuntu       # install a specific distro directly
#    bash install.sh -y debian    # install without confirmation
#    bash install.sh --list       # list available distros
#    bash install.sh --help       # show this help message
# ==============================================================================

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DISTRO_DIR="$SCRIPT_DIR/distros"
ASSUME_YES=0

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
# shellcheck source=lib/termux.sh
source "$SCRIPT_DIR/lib/termux.sh"
# shellcheck source=lib/distro.sh
source "$SCRIPT_DIR/lib/distro.sh"

usage() {
  sed -n '3,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,2\}//'
}

main() {
  local target=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      -h|--help) usage; exit 0 ;;
      -l|--list) list_distros_pretty; exit 0 ;;
      -y|--yes)  ASSUME_YES=1 ;;
      -*)        die "Unknown option: $1 (see --help)" ;;
      *)         target="$1" ;;
    esac
    shift
  done

  require_termux
  install_termux_deps

  if [[ -z "$target" ]]; then
    target="$(select_distro_menu)" || exit 0
  fi

  load_distro "$target"
  confirm_install || { log_info "Installation cancelled."; exit 0; }

  install_rootfs
  run_distro_prepare
  run_guest_setup
  create_shortcut
  show_summary
}

main "$@"
