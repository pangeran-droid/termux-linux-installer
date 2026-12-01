# Contribution Guide

Thank you for your interest in contributing!

## Submitting a contribution

1. Fork this repository on GitHub.
2. Clone your fork and create a branch:

   ```bash
   git clone https://github.com/YOUR-USERNAME/termux-linux-installer.git
   cd termux-linux-installer
   git switch -c describe-your-change
   ```

3. Make your changes, then run the relevant checks described below.
4. Commit and push your branch:

   ```bash
   git add <files-you-changed>
   git commit -m "Describe your change"
   git push -u origin describe-your-change
   ```

5. Open a pull request from your fork's branch to this repository's default branch. Describe what changed and include the checks or tests you ran.

## Ways to contribute

Contributions are welcome in many forms, including bug fixes, new features, improvements to existing distros, and documentation updates.

For any contribution:

1. Keep changes focused and consistent with the existing code and project structure.
2. Update the documentation when behavior, supported distros, or options change.
3. Test the changes that apply to your contribution and include the results in your pull request. For changes that need Termux to verify, specify the Android version and architecture.

## Adding a new distribution

1. Ensure the distribution is available in `proot-distro` (`proot-distro list`). The filename must match the alias found there; for example, `distros/fedora.sh`.
2. Create a file using the following format:

   ```bash
   # shellcheck shell=bash disable=SC2034
   DISTRO_NAME="Fedora"
   DISTRO_DESC="A brief description for the menu"

   # Optional: runs in Termux after the rootfs is installed
   distro_prepare() {
     :
   }

   # Mandatory: runs INSIDE the distribution as root
   guest_setup() {
     dnf install -y curl wget nano git htop
   }
   ```

3. `guest_setup` must be **self-contained**: its contents are passed directly into the distribution, so it cannot reference variables or functions from the Termux environment.
4. The menu will automatically load the new file; there is no need to modify `install.sh`.
5. Add the distribution to the table in `README.md`.

## Coding Rules

- Language for user-facing messages: Indonesian or English. Code comments may be in Indonesian or English.
- Use the functions `log_info`, `log_ok`, `log_warn`, `log_err`, and `die`.
- Quote variables (`"$var"`) and use `local` within functions.
- One function, one task; function names must be verbs.
- Code must pass ShellCheck:

  ```bash
  shellcheck -x install.sh lib/*.sh distros/*.sh
  ```

## Before opening a Pull Request

- [ ] `bash -n install.sh` and ShellCheck run without errors for code changes
- [ ] Relevant changes have been tested; for Termux-specific changes, include the Android version and architecture in the PR description
- [ ] README updated if supported distros, options, or usage have changed

## Reporting a bug

Open an issue and include: Android version, architecture (`uname -m`), the selected distro,
and the full error output.
