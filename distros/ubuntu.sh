# shellcheck shell=bash disable=SC2034
DISTRO_NAME="Ubuntu"
DISTRO_DESC="Easiest and most popular (recommended)"

guest_setup() {
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -y
  apt-get install -y sudo curl wget ca-certificates nano git htop locales
  sed -i 's/^# *\(en_US.UTF-8 UTF-8\)/\1/' /etc/locale.gen 2>/dev/null || true
  locale-gen >/dev/null 2>&1 || true
}
