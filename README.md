" This repository is archived and deprecated

![](./fresh-eggs.png)
# fresh-eggs

# [Donate](https://paypal.me/penguinseggs)
It took years of work to create Penguins' Eggs, and I also incurred expenses for renting the site and subscribing to Google Gemini, for the artificial intelligence that is now indispensable.

Thank you!

[![donate](https://img.shields.io/badge/Donate-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/penguinseggs)

**fresh-eggs** is the universal bootstrap installer for **Penguins' Eggs**.

Built in pure Go (`CGO_ENABLED=0`) with zero external runtime dependencies, Penguins' Eggs no longer requires distribution-specific packages (`.deb`, `.rpm`, `.pkg.tar.zst`, or `.apk`), dedicated repositories, a Go compiler, or Node.js. A single self-contained static installer (`eggs-setup-<version>-<arch>`) installs the entire suite on **any Linux distribution** (`glibc` and `musl`) across `x86_64` (`amd64`), `aarch64` (`arm64`), and `riscv64`.

# Usage

```bash
git clone https://github.com/pieroproietti/fresh-eggs
cd fresh-eggs
./fresh-eggs.sh
```

Or in a single command without cloning:

```bash
curl -fsSL https://raw.githubusercontent.com/pieroproietti/fresh-eggs/main/fresh-eggs.sh | bash
```

`fresh-eggs.sh` requires only `curl` (and `sudo` if not already running as `root`). It detects your CPU architecture, finds and downloads the latest `eggs-setup-<version>-<arch>` binary from [the basket](https://penguins-eggs.net/basket/packages/), verifies the embedded payload, and installs the binaries and shell completions (`bash`, `zsh`, `fish`).

## Options

| Option | Description |
| :--- | :--- |
| *(no flags)* | Installs `eggs`, `chef`, and `wizard` into `/usr/local/bin` (falling back to `/usr/bin`) and configures shell completions. |
| `--usr-bin` | Installs binaries directly into `/usr/bin` (recommended on distributions such as Fedora, RHEL, or Debian where `/usr/local/bin` is excluded from `sudo`'s `secure_path`). |
| `--prefix <dir>` | Installs binaries into a custom target directory. |
| `--uninstall` | Cleanly removes `eggs`, `chef`, `wizard`, and all installed shell completion files. |
| `-v`, `--version` | Downloads the latest `eggs-setup` binary and prints its version, target architecture, and payload status without installing. |
| `-h`, `--help` | Displays usage information and exits without downloading anything. |

### Examples

```bash
# Default installation (/usr/local/bin)
./fresh-eggs.sh

# Install directly into /usr/bin (sudo secure_path friendly)
./fresh-eggs.sh --usr-bin

# Upgrade to the latest release (re-run with the same flags)
./fresh-eggs.sh

# Uninstall Penguins' Eggs cleanly
./fresh-eggs.sh --uninstall
```

## What Gets Installed

A single `eggs-setup` run installs three standalone static binaries:

- **`eggs`** — **Core remastering engine & system installer**: detects your host distribution profile (`eggs detect`), resolves missing host ISO build tools on demand, produces hybrid BIOS/UEFI bootable Live ISOs (`eggs produce`, including `--clone` and LUKS2 `--crypted`), and installs the live system to disk via **Krill** (TUI/unattended) or **Calamares** (`eggs sysinstall`).
- **`wizard`** — **Interactive terminal dashboard (TUI)**: guided single-screen terminal interface for `eggs produce` (replacing the discontinued `penguins-gui` AppImage), featuring live command preview, `sudo`/`pkexec` elevation, and real-time build log streaming.
- **`chef`** — **Declarative system provisioning**: configures and customizes Linux systems using declarative YAML recipes (`chef cook`) with interactive recipe selection.

## Supported Architectures

| `uname -m` | Package Suffix | Hardware / Platform |
| :--- | :--- | :--- |
| `x86_64` | `amd64` | 64-bit Intel & AMD PCs, servers, and virtual machines |
| `aarch64` | `arm64` | 64-bit ARM (Raspberry Pi 4/5, Apple Silicon VMs, ARM servers/SBCs) |
| `riscv64` | `riscv64` | 64-bit RISC-V boards and virtual machines |

# Repository layout

```text
fresh-eggs.sh                  # universal bootstrap installer for eggs-setup
publish/                       # basket.sh, sourceforge.sh, and common.sh
```

# DOWNLOADS
All materials are available on my Google Drive [penguins-eggs](https://drive.google.com/drive/folders/19fwjvsZiW0Dspu2Iq-fQN0J-PDbKBlYY); feel free to visit and browse.
### [SUPPORTED-ISOS](https://drive.google.com/drive/folders/1E6MtIt6-GfgoMyqFoDNsg2j64liVi2JZ)
### [penguins-eggs.net universal packages](https://penguins-eggs.net/basket/packages/)
### [google drive isos](https://drive.google.com/drive/folders/1Wc07Csh8kJvqENj3oL-VDBU3E6eA9CLU)
### [sourceforge universal packages](https://sourceforge.net/projects/penguins-eggs/files/Packages/)
### [sourceforge isos](https://sourceforge.net/projects/penguins-eggs/files/Isos/)

# Just for the author: package publishing

After building universal release binaries in `../penguins-eggs` (`make release`), `publish/basket.sh` and `publish/sourceforge.sh` stage `eggs-setup-<version>-{amd64,arm64,riscv64}` along with `DOCS/README.html` (for the web basket) or `DOCS/README.md` (for SourceForge) and synchronize them via `rsync --delete`. Pass `--dry-run` (`-n`) to preview remote changes before syncing. See [publish/README.md](./publish/README.md) for configuration details.

Copyright (c) 2022 - 2026
[Piero Proietti](https://penguins-eggs.net/about-me.html), dual licensed under
the MIT or GPL Version 2 licenses.
