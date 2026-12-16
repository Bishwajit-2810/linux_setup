# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

A personal Arch Linux post-installation toolkit. The `arch/` folder contains parallel setup scripts (one using `yay`, one using `paru`), plain-text package lists, and a manual-setup reference. Shared terminal/desktop configuration lives at the repo root in `config/` and `toolv2/`.

## Repository Layout

```text
.
├── arch/                  — Arch Linux setup kit
│   ├── setup_yay.sh       — installer using yay
│   ├── setup_paru.sh      — installer using paru
│   ├── manual_setup.txt   — 33-section manual reference
│   ├── packages/{pacman,aur,gnome,kde,flatpak,uninstall}.txt
│   └── packages/system_setup.txt — service, libvirt network, and group directives
├── config/                — shared drop-in config (.bashrc, starship, fastfetch)
├── toolv2/                — shared topic-grouped command references
```

## Running the Setup Scripts

```bash
cd arch
bash setup_yay.sh    # then choose option 6 (dry run) to preview
bash setup_paru.sh

chmod +x setup_yay.sh && ./setup_yay.sh
```

The interactive menu offers: install pacman packages, install AUR packages, install GNOME packages, install KDE packages, install Flatpak apps, uninstall packages, dry run, configure system setup, check status, exit. Both scripts read their package lists from the sibling `packages/` directory (`$SCRIPT_DIR/packages`), so they must be run from inside their own distro folder.

## Architecture

**Setup scripts and lists** — `arch/` holds two parallel scripts (`setup_yay.sh`, `setup_paru.sh`) that are functionally identical except for the AUR helper used (`yay` vs `paru`). Package lists (`packages/pacman.txt`, `packages/aur.txt`, `packages/gnome.txt`, `packages/kde.txt`, `packages/uninstall.txt`, and `packages/flatpak.txt`) are plain text — one package per line, `#` comments and blank lines ignored — and are the primary thing to edit when adding/removing packages. `packages/system_setup.txt` is a directive list with one `service <unit>`, `network <libvirt-network>`, or `group <group>` entry per line.

**Desktop packages are split out** — packages genuinely tied to a specific *desktop* live in their own list, not in `pacman.txt`/`aur.txt`. GNOME packages (the shell, `gdm`, extensions, `gnome-tweaks`, `extension-manager`, `gnome-boxes`) live in `packages/gnome.txt` (menu option 3); KDE Plasma packages (the desktop/shell, `kwin`, `sddm`, `systemsettings`, Plasma integration like `plasma-nm`/`bluedevil`/`powerdevil`, and KDE apps like `dolphin`/`konsole`/`kate`) live in `packages/kde.txt` (menu option 4). Each is installed by its own function (`install_gnome_packages`, `install_kde_packages`) which always uses the AUR helper (`yay`/`paru` handle both repo and AUR packages). Install only the list matching your desktop; skip the others. Keep the scope tight: generic GTK4/libadwaita or Qt apps that run on any desktop belong in `aur.txt`, not here — only add a package to `gnome.txt`/`kde.txt` if it requires or only makes sense under that desktop.

**`config/`** (shared, repo root) — Drop-in configuration files meant to be copied to their target locations:

- `config/.bashrc` → `~/.bashrc` (starship init, pyenv, nvm, flutter PATH, LM Studio CLI)
- `config/starship.toml` → `~/.config/starship.toml`
- `config/fastfetch/` → `~/.config/fastfetch/` (includes presets and ASCII art assets)

**`toolv2/`** (shared, repo root) — Plain-text command references regrouped by category: `apps/`, `desktop/`, `runtime/`, `system/`. Use these when looking up by topic.

**`arch/manual_setup.txt`** — The canonical manual setup reference with 33 numbered sections (network → AUR helper → drivers → services → fonts → display → IDEs → runtimes → apps → AI → virt → DBs → misc) plus service-status and maintenance appendices. Not meant to be executed top-to-bottom — pick the sections that apply.

## Key Conventions

- Both scripts use `set -euo pipefail` — any failure exits immediately.
- Logging helpers `log()`, `warn()`, `error()`, `info()` use ANSI colors (green/yellow/red/cyan).
- Duplicate entries may exist in the package arrays intentionally (idempotent due to `--needed` flag in pacman/paru/yay).
- Commented-out AUR packages (e.g. `#vscodium-bin`) mark packages known to have issues or intentionally skipped.
- The `uninstall.txt` list targets bloat/replaced packages from a default install.

## `.bashrc` Configuration

Canonical working copy lives at `config/.bashrc`. Key exports to be aware of when working on Flutter or Python tooling:

- Flutter: `export PATH="$PATH:$HOME/.softwares/flutter/bin"`
- Chrome for Flutter: `export CHROME_EXECUTABLE=/usr/bin/google-chrome-stable`
- pyenv init hooks required for Python version switching
- nvm sourced via `/usr/share/nvm/init-nvm.sh`
- LM Studio CLI: `export PATH="$PATH:$HOME/.lmstudio/bin"`
- Flutter pub binaries: `export PATH="$PATH:$HOME/.pub-cache/bin"`

Older topic notes live in `toolv2/runtime/bash.txt`.
