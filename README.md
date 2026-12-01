<div align="center">
  <img src=".github/assets/logo.jpeg" alt="termux-linux-installer logo" width="650" />

  #  TERMUX LINUX INSTALLER

  Install a Linux distro (CLI) on Android via **Termux + proot-distro** with a single command.
  Log in directly as `root` inside the `proot` environment (not the actual Android root).

  [![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Termux-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://termux.dev/)
  [![Shell](https://img.shields.io/badge/Language-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
  [![Proot](https://img.shields.io/badge/Environment-PRoot--Distro-1793D1?style=for-the-badge&logo=linux&logoColor=white)](https://github.com/termux/proot-distro)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)
  [![GitHub stars](https://img.shields.io/github/stars/pangeran-droid/termux-linux-installer?style=for-the-badge&logo=github&color=181717)](https://github.com/pangeran-droid/termux-linux-installer/stargazers)
  [![GitHub last commit](https://img.shields.io/github/last-commit/pangeran-droid/termux-linux-installer?style=for-the-badge&logo=git&color=F05032)](https://github.com/pangeran-droid/termux-linux-installer/commits)

</div>

## Supported Distros

| ID          | Distro     |
|-------------|------------|
| `ubuntu`    | Ubuntu     |
| `debian`    | Debian     |
| `alpine`    | Alpine     |
| `archlinux` | Arch Linux |

## Usage

```bash
pkg install -y git
git clone https://github.com/pangeran-droid/termux-linux-installer.git
cd termux-linux-installer
bash install.sh
```

Example:

```bash
╭──────────────────────────────────────────────────────────╮
│  🐧  TERMUX LINUX INSTALLER                              │
│  Run Linux CLI distros on Android via proot-distro       │
╰──────────────────────────────────────────────────────────╯
Usage:
  bash install.sh              # interactive menu
  bash install.sh ubuntu       # install a specific distro directly
  bash install.sh -y debian    # install without confirmation
  bash install.sh --list       # list available distros
  bash install.sh --help       # show this help message
```

Once finished, log in using:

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

We welcome contributions from developers of all experience levels!

If you'd like to help improve this project — whether it's fixing bugs, adding features, or improving documentation — follow our contributing guide:

[Read the CONTRIBUTING.md guide](CONTRIBUTING.md).

## License

MIT, see [LICENSE](LICENSE).
