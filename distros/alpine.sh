# shellcheck shell=bash disable=SC2034
DISTRO_NAME="Alpine"
DISTRO_DESC="Very light (save storage)"

# Alpine doesn't have bash yet, while guest_setup is run with bash.
distro_prepare() {
  proot-distro login alpine -- sh -c "apk update && apk add --no-cache bash"
}

guest_setup() {
  apk update
  apk add --no-cache sudo curl wget ca-certificates nano git htop bash
}
