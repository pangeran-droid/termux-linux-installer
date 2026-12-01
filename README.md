<div align="center">
  <img src=".github/assets/logo.jpeg" alt="TUX-DROID logo" width="650" />

  # TUX-DROID

  Install and run Linux command-line distributions on Android with **Termux** and **proot-distro**.
  Each distribution runs in a PRoot environment; its `root` user is not Android's actual root user.

  [![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Termux-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://termux.dev/)
  [![Shell](https://img.shields.io/badge/Language-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
  [![Proot](https://img.shields.io/badge/Environment-PRoot--Distro-1793D1?style=for-the-badge&logo=linux&logoColor=white)](https://github.com/termux/proot-distro)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)
  [![GitHub stars](https://img.shields.io/github/stars/pangeran-droid/tux-droid?style=for-the-badge&logo=github&color=181717)](https://github.com/pangeran-droid/tux-droid/stargazers)
  [![GitHub last commit](https://img.shields.io/github/last-commit/pangeran-droid/tux-droid?style=for-the-badge&logo=git&color=F05032)](https://github.com/pangeran-droid/tux-droid/commits)

</div>

## Supported distributions

| ID          | Distro     |
|-------------|------------|
| `ubuntu`    | Ubuntu     |
| `debian`    | Debian     |
| `alpine`    | Alpine     |
| `archlinux` | Arch Linux ARM (aarch64) |

Arch Linux ARM uses the official `aarch64` root filesystem. TUX-DROID verifies its signature before importing it into `proot-distro`.

## Usage

Run these commands in Termux:

```bash
pkg install -y git
git clone https://github.com/pangeran-droid/tux-droid.git
cd tux-droid
bash install.sh
```

Example:

```text

██████ ██  ██ ██  ██   ████▄  █████▄  ▄████▄ ██ ████▄
  ██   ██  ██  ████    ██  ██ ██▄▄██▄ ██  ██ ██ ██  ██
  ██   ▀████▀ ██  ██   ████▀  ██   ██ ▀████▀ ██ ████▀

  TUX-DROID — Termux Linux Installer
  Install and run Linux distros on Android with proot-distro

Usage:
  bash install.sh              # interactive menu
  bash install.sh ubuntu       # install a specific distro directly
  bash install.sh -y debian    # install without confirmation
  bash install.sh --list       # list available distros
  bash install.sh --help       # show this help message

```

After installation, log in with the generated command for your distribution:

```bash
login-ubuntu      # or login-debian, login-alpine, login-archlinux
```

## Project Structure

```
install.sh        main workflow (menu, arguments)
lib/
  common.sh       logging and error handling (die)
  termux.sh       check Termux and host dependencies
  distro.sh       load distro plugins, install rootfs, run setup
distros/
  <id>.sh         one file per distro (menu is generated automatically from this folder)
```

## Contributing

Contributions to TUX-DROID are welcome, whether you're fixing a bug, adding a feature or distribution, or improving the documentation.

See the [contribution guide](CONTRIBUTING.md) for setup instructions, coding guidelines, and testing expectations.

## License

MIT, see [LICENSE](LICENSE).
