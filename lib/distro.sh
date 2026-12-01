# shellcheck shell=bash
# Distro logic: load plugins from distros/*.sh, install rootfs, and execute setup.
#
# Contract for a distro file (distros/<id>.sh), where <id> is the alias name in proot-distro:
#   DISTRO_NAME   (required) display name
#   DISTRO_DESC   (optional) brief description for the menu
#   distro_prepare (optional) function; runs in Termux after the rootfs is installed
#   distro_install (optional) function; runs in Termux to install a custom rootfs
#   guest_setup   (required) function; runs INSIDE the distro as root
#                          (must be self-contained: cannot use host variables/functions)

: "${DISTRO_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/../distros" && pwd)}"

DISTRO_ID=""
DISTRO_NAME=""
DISTRO_DESC=""

list_distros() {
  local f
  for f in "$DISTRO_DIR"/*.sh; do
    [[ -e "$f" ]] || continue
    basename "$f" .sh
  done
}

distro_meta() {
  # Executed in a subshell to avoid polluting the main variables.
  (
    # shellcheck source=/dev/null
    source "$DISTRO_DIR/$1.sh"
    printf '%s|%s' "${DISTRO_NAME:-$1}" "${DISTRO_DESC:-}"
  )
}

list_distros_pretty() {
  local id meta name desc
  for id in $(list_distros); do
    meta="$(distro_meta "$id")"
    IFS='|' read -r name desc <<<"$meta"
    printf '  %-12s %s - %s\n' "$id" "$name" "$desc"
  done
}

# Displays a menu and prints the selected distro ID to stdout (menu output goes to stderr).
select_distro_menu() {
  local ids=() id meta name desc i choice
  mapfile -t ids < <(list_distros)
  [[ ${#ids[@]} -gt 0 ]] || die "No distros found in $DISTRO_DIR"

  while true; do
    {
      echo ""
      echo "=== SELECT LINUX DISTRO ==="
      i=1
      for id in "${ids[@]}"; do
        meta="$(distro_meta "$id")"
        IFS='|' read -r name desc <<<"$meta"
        printf '%d) %-12s %s\n' "$i" "$name" "${desc:+- $desc}"
        i=$((i + 1))
      done
      echo "0) Exit"
    } >&2
    read -r -p "Selection [0-${#ids[@]}]: " choice >&2

    if [[ "$choice" == "0" ]]; then
      return 1
    elif [[ "$choice" =~ ^[0-9]+$ ]] && ((choice >= 1 && choice <= ${#ids[@]})); then
      echo "${ids[choice - 1]}"
      return 0
    fi
    log_warn "Invalid selection." >&2
  done
}

load_distro() {
  local id="$1" file
  [[ "$id" =~ ^[a-z0-9_-]+$ ]] || die "Invalid distro name: $id"
  file="$DISTRO_DIR/$id.sh"
  [[ -f "$file" ]] || die "Distro '$id' not found. See list: bash install.sh --list"

  unset -f distro_prepare distro_install guest_setup
  DISTRO_NAME=""
  DISTRO_DESC=""
  # shellcheck source=/dev/null
  source "$file"

  [[ -n "$DISTRO_NAME" ]] || die "$file: DISTRO_NAME is not set."
  declare -F guest_setup >/dev/null || die "$file: guest_setup function is not defined."
  DISTRO_ID="$id"
}

rootfs_dir() {
  echo "$PREFIX/var/lib/proot-distro/installed-rootfs/$DISTRO_ID"
}

confirm_install() {
  echo ""
  echo "Distro : $DISTRO_NAME ($DISTRO_ID)"
  echo "Login  : root (inside proot, not the actual Android root)"
  [[ "$ASSUME_YES" -eq 1 ]] && return 0

  local ans
  read -r -p "Continue installation? [y/N]: " ans
  [[ "$ans" =~ ^[Yy]$ ]]
}

install_rootfs() {
  if [[ -d "$(rootfs_dir)" ]]; then
    log_warn "$DISTRO_NAME already installed, download step skipped."
  else
    log_info "Downloading and installing $DISTRO_NAME..."
    if declare -F distro_install >/dev/null; then
      distro_install "$DISTRO_ID" || die "Installation of $DISTRO_NAME failed."
    else
      proot-distro install "$DISTRO_ID" || die "Installation of $DISTRO_NAME failed."
    fi
  fi
}

run_distro_prepare() {
  if declare -F distro_prepare >/dev/null; then
    log_info "Specific preparation for $DISTRO_NAME..."
    distro_prepare || die "Failed to prepare $DISTRO_NAME."
  fi
}

run_guest_setup() {
  log_info "Configuring $DISTRO_NAME (do not close, this may take a few minutes)..."
  # The contents of the guest_setup function are passed as-is to bash inside the distro.
  proot-distro login "$DISTRO_ID" --shared-tmp -- \
    bash -c "set -e; $(declare -f guest_setup); guest_setup" \
    || die "Configuration of $DISTRO_NAME failed."
}

create_shortcut() {
  local cmd="$PREFIX/bin/login-$DISTRO_ID"
  cat >"$cmd" <<SHORTCUT
#!/usr/bin/env bash
exec proot-distro login $DISTRO_ID --shared-tmp "\$@"
SHORTCUT
  chmod +x "$cmd"
}

show_summary() {
  echo ""
  log_ok "Installation complete!"
  echo "------------------------------------------------"
  echo "  Distro : $DISTRO_NAME"
  echo "  Login  : root"
  echo "------------------------------------------------"
  echo ""
  echo "Login to Linux with the command:"
  echo "  login-$DISTRO_ID"
  echo ""
}
