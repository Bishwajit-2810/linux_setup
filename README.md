# 🚀 Arch Linux Setup Kit

A personal collection of scripts and configuration files for a fast, consistent post-installation setup on **Arch Linux**.

---

## ✨ Features

- **⚡ Automated Installation:** Interactive scripts to install packages from the official repos and the AUR using either `paru` or `yay`.
- **🔧 Editable Package Lists:** Packages live in plain text files under `arch/packages/` — add or remove a package by editing a single line, no scripting needed.
- **🐢 Optional GNOME Layer:** Packages tied to the GNOME desktop (shell, `gdm`, extensions, tweaks, `gnome-boxes`) are split into `packages/gnome.txt` and installed via a dedicated menu option — skip it entirely on a non-GNOME desktop. Generic GTK apps stay in `aur.txt`.
- **🐬 Optional KDE Layer:** Packages tied to the KDE Plasma desktop (Plasma shell, `kwin`, `sddm`, `systemsettings`, integration like `plasma-nm`/`bluedevil`/`powerdevil`, and KDE apps like `dolphin`/`konsole`/`kate`) are split into `packages/kde.txt` and installed via their own menu option — skip it on a non-KDE desktop. Generic Qt apps stay in `aur.txt`.
- **🎨 Post-Installation Configuration:** The shared `config/` directory holds drop-in configs for `fastfetch`, `starship`, and a working `.bashrc`.
- **🗂️ Organized Guides:** The shared `toolv2/` directory groups command references by topic for faster lookup.
- **📖 Manual Setup Guide:** `arch/manual_setup.txt` documents manual steps in numbered sections.

---

## 📦 What's Inside?

```text
.
├── arch/                    — Arch Linux setup kit
│   ├── setup_paru.sh        — installer using paru
│   ├── setup_yay.sh         — installer using yay
│   ├── manual_setup.txt     — step-by-step manual reference (33 sections)
│   └── packages/
│       ├── pacman.txt       — official repo packages
│       ├── aur.txt          — AUR packages
│       ├── gnome.txt        — GNOME desktop, extensions & GNOME apps
│       ├── kde.txt          — KDE Plasma desktop, session & KDE apps
│       ├── flatpak.txt      — Flathub application IDs
│       ├── system_setup.txt — services, libvirt networks & user groups
│       └── uninstall.txt    — packages to remove (bloat / replaced apps)
├── config/                  — shared drop-in configuration
│   ├── .bashrc              — working bash config (starship, pyenv, nvm, flutter)
│   ├── fastfetch/           — system-info display configs, presets, assets
│   └── starship.toml        — terminal prompt config
├── toolv2/                  — shared topic-grouped command references
│   ├── apps/                — flathub, ollama, xampp, vscode extensions, ytDown
│   ├── desktop/             — battery (CPU/thermal), power_profiles (KDE), ai_local, fastfetch, …
│   ├── runtime/             — paru, bash, node, python, anaconda
│   └── system/              — ethernet, fonts, gdm, grub
```

---

## 📝 How to Use

**1. Clone the repository**

```bash
git clone https://github.com/Bishwajit-2810/arch_setup
cd arch_setup
```

**2. Enter the setup folder**

```bash
cd arch
```

**3. Edit package lists** _(optional)_

Open any file under `packages/` and add or remove packages before running. Lines starting with `#` are treated as comments and ignored.

```text
packages/pacman.txt    — official repo packages
packages/aur.txt       — AUR packages
packages/gnome.txt     — GNOME desktop / extensions / GNOME apps
packages/kde.txt       — KDE Plasma desktop / session / KDE apps
packages/flatpak.txt   — Flathub application IDs
packages/uninstall.txt — packages to uninstall
```

For system setup actions, edit `packages/system_setup.txt`. Add one directive per line using `service <unit>`, `network <libvirt-network>`, or `group <group>`.

**4. Make the script executable and run it**

Choose either `paru` or `yay` as your AUR helper:

```bash
chmod u+x setup_paru.sh && ./setup_paru.sh
# or
chmod u+x setup_yay.sh && ./setup_yay.sh
```

The AUR helper is installed automatically if missing.

**5. Follow the menu**

```text
1) Install official (pacman) packages
2) Install AUR packages
3) Install GNOME packages (desktop, extensions, GNOME apps)
4) Install KDE packages (Plasma desktop, session, KDE apps)
5) Install Flatpak apps
6) Uninstall packages
7) Dry run (preview)
8) Configure system services and permissions
9) Check setup status
10) Exit
```

---

---

## ⚠️ Important Notes

- Always run **option 7 (dry run)** first to preview package changes before applying them.
- The scripts require `sudo` privileges.
- Some packages need extra steps after install — check `arch/manual_setup.txt` and the shared `toolv2/` references.

**Happy Arching!** 😄
