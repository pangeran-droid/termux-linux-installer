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

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_CYAN=$'\033[38;5;45m'
  C_GREEN=$'\033[38;5;48m'
  C_YELLOW=$'\033[38;5;220m'
  C_GRAY=$'\033[38;5;244m'
else
  C_RESET="" C_BOLD="" C_CYAN="" C_GREEN="" C_YELLOW="" C_GRAY=""
fi

show_banner() {
  printf '%b' "${C_CYAN}${C_BOLD}"
  cat <<'EOF'

██████ ██  ██ ██  ██   ████▄  █████▄  ▄████▄ ██ ████▄
  ██   ██  ██  ████    ██  ██ ██▄▄██▄ ██  ██ ██ ██  ██
  ██   ▀████▀ ██  ██   ████▀  ██   ██ ▀████▀ ██ ████▀

EOF
  printf '%b\n' "  ${C_CYAN}${C_BOLD}TUX-DROID${C_RESET} ${C_GRAY}— Termux Linux Installer${C_RESET}"
  printf '%b\n' "  ${C_GRAY}Install and run Linux distros on Android with proot-distro${C_RESET}"
  printf '\n'
}

usage() {
  cat <<EOF
${C_BOLD}${C_YELLOW}Usage:${C_RESET}
  ${C_GREEN}bash install.sh${C_RESET}              ${C_GRAY}# interactive menu${C_RESET}
  ${C_GREEN}bash install.sh ubuntu${C_RESET}       ${C_GRAY}# install a specific distro directly${C_RESET}
  ${C_GREEN}bash install.sh -y debian${C_RESET}    ${C_GRAY}# install without confirmation${C_RESET}
  ${C_GREEN}bash install.sh --list${C_RESET}       ${C_GRAY}# list available distros${C_RESET}
  ${C_GREEN}bash install.sh --help${C_RESET}       ${C_GRAY}# show this help message${C_RESET}
EOF
}

main() {
  show_banner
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
