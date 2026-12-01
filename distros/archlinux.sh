# shellcheck shell=bash disable=SC2034
DISTRO_NAME="Arch Linux"
DISTRO_DESC="Rolling release, for experienced users"

guest_setup() {
  # The Arch Linux ARM keyring is often not yet initialized in a fresh rootfs.
  pacman-key --init
  pacman-key --populate archlinuxarm 2>/dev/null || pacman-key --populate || true

  # Newer versions of pacman use a sandbox that does not function within proot.
  local opts=()
  if pacman --help 2>&1 | grep -q -- '--disable-sandbox'; then
    opts=(--disable-sandbox)
  fi

  pacman -Syu --noconfirm "${opts[@]}"
  pacman -S --noconfirm --needed "${opts[@]}" sudo curl wget ca-certificates nano git htop
}
