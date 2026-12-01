# shellcheck shell=bash disable=SC2034
DISTRO_NAME="Arch Linux ARM"
DISTRO_DESC="Rolling release for aarch64"

distro_install() (
  local distro_id="$1"
  # Official Arch Linux ARM release-signing key fingerprint.
  local fingerprint="68B3537F39A313B3E574D06777193F152BDBE6A6"
  local archive_url="http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz"
  local temp_dir gnupg_home archive signature actual_fingerprint

  if [[ "$(uname -m)" != "aarch64" ]]; then
    log_err "Arch Linux ARM is supported only on aarch64 devices."
    return 1
  fi

  if ! command -v gpg >/dev/null 2>&1; then
    pkg install -y gnupg || {
      log_err "Failed to install gnupg for verifying the Arch Linux ARM rootfs."
      return 1
    }
  fi

  temp_dir="$(mktemp -d)" || {
    log_err "Failed to create a temporary directory for the Arch Linux ARM rootfs."
    return 1
  }
  trap 'rm -rf -- "$temp_dir"' EXIT

  gnupg_home="$temp_dir/gnupg"
  mkdir -m 700 "$gnupg_home" || {
    log_err "Failed to create a temporary GnuPG home."
    return 1
  }

  archive="$temp_dir/ArchLinuxARM-aarch64-latest.tar.gz"
  signature="$archive.sig"
  log_info "Downloading the official Arch Linux ARM rootfs and signature..."
  curl --fail --location --proto '=http,https' --proto-redir '=http,https' \
    --output "$archive" "$archive_url" || {
    log_err "Failed to download the Arch Linux ARM rootfs."
    return 1
  }
  curl --fail --location --proto '=http,https' --proto-redir '=http,https' \
    --output "$signature" "$archive_url.sig" || {
    log_err "Failed to download the Arch Linux ARM rootfs signature."
    return 1
  }

  gpg --batch --homedir "$gnupg_home" \
    --keyserver hkps://keyserver.ubuntu.com --recv-keys "$fingerprint" || {
    log_err "Failed to retrieve the Arch Linux ARM signing key."
    return 1
  }

  actual_fingerprint="$(
    gpg --batch --homedir "$gnupg_home" --with-colons \
      --fingerprint "$fingerprint" |
      awk -F: '$1 == "fpr" { print $10; exit }'
  )"
  if [[ "$actual_fingerprint" != "$fingerprint" ]]; then
    log_err "The retrieved Arch Linux ARM signing key has an unexpected fingerprint."
    return 1
  fi

  gpg --batch --homedir "$gnupg_home" --verify "$signature" "$archive" || {
    log_err "The Arch Linux ARM rootfs signature is invalid."
    return 1
  }

  log_info "Installing the verified Arch Linux ARM rootfs..."
  proot-distro install "$archive" --name "$distro_id" || {
    log_err "proot-distro could not install the Arch Linux ARM rootfs."
    return 1
  }
)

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
