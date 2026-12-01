# Contributing to TUX-DROID

Thanks for helping improve TUX-DROID! Contributions of all sizes are welcome, including bug fixes, features, distribution support, and documentation.

## Submitting a contribution

1. Fork this repository on GitHub.
2. Clone your fork and create a branch:

   ```bash
   git clone https://github.com/YOUR-USERNAME/tux-droid.git
   cd tux-droid
   git switch -c describe-your-change
   ```

3. Make focused changes and run the relevant checks described below.
4. Commit and push your branch:

   ```bash
   git add <files-you-changed>
   git commit -m "Describe your change"
   git push -u origin describe-your-change
   ```

5. Open a pull request from your fork's branch to this repository's default branch. Explain the change and include the checks or tests you ran.

## Ways to contribute

You can contribute by fixing bugs, adding features or distribution support, improving existing distro setup, and updating documentation.

For any contribution:

1. Keep changes focused and consistent with the existing code and project structure.
2. Update the documentation when behavior, supported distros, or options change.
3. Test the changes that apply to your contribution and include the results in your pull request. For changes that need Termux to verify, specify the Android version and architecture.

## Adding a new distribution

1. For a standard plugin, check that the distribution is available in `proot-distro` (`proot-distro list`) and name the file after its alias, such as `distros/fedora.sh`. For a custom rootfs, use `distro_install` as described below.
2. Create a file using the following format:

   ```bash
   # shellcheck shell=bash disable=SC2034
   DISTRO_NAME="Fedora"
   DISTRO_DESC="A brief description for the menu"

   # Optional: installs a custom rootfs in Termux before setup
   distro_install() {
     :
   }

   # Optional: runs in Termux after the rootfs is installed
   distro_prepare() {
     :
   }

   # Mandatory: runs INSIDE the distribution as root
   guest_setup() {
     dnf install -y curl wget nano git htop
   }
   ```

3. `distro_install`, if needed, runs in Termux instead of the default `proot-distro install <alias>` step. Keep host-side rootfs installation logic there.
4. `guest_setup` must be **self-contained**: it runs inside the distribution as root and cannot reference variables or functions from the Termux environment.
5. The menu will automatically load the new file; there is no need to modify `install.sh`.
6. Add the distribution to the table in `README.md`.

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
