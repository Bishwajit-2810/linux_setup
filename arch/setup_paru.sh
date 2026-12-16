#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$SCRIPT_DIR/packages"

# ── Colors & Styles ────────────────────────────────────────────────────────────
R="\033[0m"
BOLD="\033[1m"
DIM="\033[2m"

RED="\033[1;31m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
CYAN="\033[1;36m"
WHITE="\033[1;37m"
GRAY="\033[0;90m"

# ── Logging ────────────────────────────────────────────────────────────────────
log()   { echo -e "${GREEN}  ✔  ${BOLD}$*${R}"; }
warn()  { echo -e "${YELLOW}  ⚠  $*${R}"; }
error() { echo -e "${RED}  ✘  ${BOLD}$*${R}" >&2; }
info()  { echo -e "${CYAN}  ›  $*${R}"; }

# ── Helpers ────────────────────────────────────────────────────────────────────
load_packages() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    error "Package file not found: $file"
    exit 1
  fi
  grep -v '^\s*#' "$file" | grep -v '^\s*$' | awk '{print $1}'
}

pkg_count() { load_packages "$1" | wc -l | tr -d ' '; }

divider() { echo -e "${GRAY}  ────────────────────────────────────────────────${R}"; }

# ── Header ─────────────────────────────────────────────────────────────────────
print_header() {
  clear
  echo
  echo -e "${BOLD}${BLUE}  ╔══════════════════════════════════════════════╗${R}"
  echo -e "${BOLD}${BLUE}  ║${R}                                              ${BOLD}${BLUE}║${R}"
  echo -e "${BOLD}${BLUE}  ║${R}  ${BOLD}${WHITE}         ARCH LINUX SETUP KIT             ${R}  ${BOLD}${BLUE}║${R}"
  echo -e "${BOLD}${BLUE}  ║${R}  ${DIM}${GRAY}          AUR helper  ›  paru             ${R}  ${BOLD}${BLUE}║${R}"
  echo -e "${BOLD}${BLUE}  ║${R}                                              ${BOLD}${BLUE}║${R}"
  echo -e "${BOLD}${BLUE}  ╚══════════════════════════════════════════════╝${R}"
  echo
}

# ── Menu ───────────────────────────────────────────────────────────────────────
main_menu() {
  print_header

  local n_pacman n_aur n_gnome n_kde n_remove n_flatpak
  n_pacman=$(pkg_count "$PKG_DIR/pacman.txt")
  n_aur=$(pkg_count "$PKG_DIR/aur.txt")
  n_gnome=$(pkg_count "$PKG_DIR/gnome.txt")
  n_kde=$(pkg_count "$PKG_DIR/kde.txt")
  n_remove=$(pkg_count "$PKG_DIR/uninstall.txt")
  n_flatpak=$(pkg_count "$PKG_DIR/flatpak.txt")

  echo -e "${BOLD}${WHITE}  Packages${R}"
  echo -e "  ${GRAY}pacman.txt${R}    ${CYAN}${n_pacman} packages${R}"
  echo -e "  ${GRAY}aur.txt${R}       ${CYAN}${n_aur} packages${R}"
  echo -e "  ${GRAY}gnome.txt${R}     ${CYAN}${n_gnome} packages${R}"
  echo -e "  ${GRAY}kde.txt${R}       ${CYAN}${n_kde} packages${R}"
  echo -e "  ${GRAY}flatpak.txt${R}   ${CYAN}${n_flatpak} apps${R}"
  echo -e "  ${GRAY}uninstall.txt${R} ${CYAN}${n_remove} packages${R}"
  echo
  divider
  echo
  echo -e "  ${BOLD}${GREEN} 1${R}  ${WHITE}Install pacman packages${R}     ${DIM}${GRAY}[${n_pacman}]${R}"
  echo -e "  ${BOLD}${GREEN} 2${R}  ${WHITE}Install AUR packages${R}        ${DIM}${GRAY}[${n_aur}]${R}"
  echo -e "  ${BOLD}${GREEN} 3${R}  ${WHITE}Install GNOME packages${R}      ${DIM}${GRAY}[${n_gnome}]${R}"
  echo -e "  ${BOLD}${GREEN} 4${R}  ${WHITE}Install KDE packages${R}        ${DIM}${GRAY}[${n_kde}]${R}"
  echo -e "  ${BOLD}${GREEN} 5${R}  ${WHITE}Install Flatpak apps${R}        ${DIM}${GRAY}[${n_flatpak}]${R}"
  echo -e "  ${BOLD}${YELLOW} 6${R}  ${WHITE}Uninstall packages${R}          ${DIM}${GRAY}[${n_remove}]${R}"
  echo -e "  ${BOLD}${CYAN} 7${R}  ${WHITE}Dry run preview${R}"
  echo -e "  ${BOLD}${GREEN} 8${R}  ${WHITE}Configure system services and permissions${R}"
  echo -e "  ${BOLD}${CYAN} 9${R}  ${WHITE}Check setup status${R}"
  echo -e "  ${BOLD}${RED}10${R}  ${WHITE}Exit${R}"
  echo
  divider
  echo
  echo -ne "  ${BOLD}Choose [1-10]:${R} "
  read -r choice
  echo

  case "$choice" in
    1) install_pacman_packages ;;
    2) install_paru; install_aur_packages ;;
    3) install_paru; install_gnome_packages ;;
    4) install_paru; install_kde_packages ;;
    5) install_flatpak_apps ;;
    6) install_paru; uninstall_packages ;;
    7) show_dry_run ;;
    8) configure_system ;;
    9) check_setup_status ;;
    10) echo -e "  ${CYAN}Goodbye!${R}\n"; exit 0 ;;
    *) error "Invalid option — please choose 1 to 10." ;;
  esac

  echo
  echo -ne "  ${DIM}Press Enter to return to the menu...${R}"
  read -r
  main_menu
}

# ── Actions ────────────────────────────────────────────────────────────────────
check_sudo() {
  if ! sudo -v; then
    error "Sudo access is required."
    exit 1
  fi
}

load_system_setup() {
  local file="$PKG_DIR/system_setup.txt"
  local line action target extra line_number=0
  SYSTEM_SERVICES=()
  SYSTEM_NETWORKS=()
  SYSTEM_GROUPS=()

  if [[ ! -f "$file" ]]; then
    error "System setup file not found: $file"
    return 1
  fi

  while IFS= read -r line || [[ -n "$line" ]]; do
    ((line_number += 1))
    [[ "$line" =~ ^[[:space:]]*(#|$) ]] && continue
    read -r action target extra <<<"$line"
    if [[ -z "$target" || -n "$extra" ]]; then
      error "Invalid system setup entry at $file:$line_number"
      return 1
    fi

    case "$action" in
      service) SYSTEM_SERVICES+=("$target") ;;
      network) SYSTEM_NETWORKS+=("$target") ;;
      group) SYSTEM_GROUPS+=("$target") ;;
      *)
        error "Unknown system setup action '$action' at $file:$line_number"
        return 1
        ;;
    esac
  done < "$file"
}

configure_system() {
  local service network group
  local network_info
  load_system_setup

  echo
  info "Configuring system services, networks, and permissions..."
  for service in "${SYSTEM_SERVICES[@]}"; do
    sudo systemctl enable --now "$service"
  done
  for network in "${SYSTEM_NETWORKS[@]}"; do
    if ! network_info=$(sudo virsh net-info "$network"); then
      error "Could not read the libvirt network '$network' status"
      return 1
    fi
    if ! grep -qE '^Active:[[:space:]]+yes$' <<<"$network_info"; then
      sudo virsh net-start "$network"
    fi
    sudo virsh net-autostart "$network"
  done
  for group in "${SYSTEM_GROUPS[@]}"; do
    sudo usermod -aG "$group" "$USER"
  done
  log "System services and permissions configured."
  if ((${#SYSTEM_GROUPS[@]} > 0)); then
    warn "Log out and back in for group membership changes to take effect."
  fi
}

install_flatpak_apps() {
  local -a apps
  mapfile -t apps < <(load_packages "$PKG_DIR/flatpak.txt")

  if ! command -v flatpak &>/dev/null; then
    error "Flatpak is not installed. Install it first, then retry."
    return 1
  fi

  echo
  flatpak remote-add --user --if-not-exists flathub \
    https://flathub.org/repo/flathub.flatpakrepo
  flatpak install --user --assumeyes flathub "${apps[@]}"
  log "Flatpak apps installed successfully."
}

check_setup_status() {
  local service
  local network
  local group
  local journal
  local app
  load_system_setup

  local -a apps
  mapfile -t apps < <(load_packages "$PKG_DIR/flatpak.txt")

  echo
  echo -e "${BOLD}${WHITE}  Service status${R}"
  for service in "${SYSTEM_SERVICES[@]}"; do
    if systemctl is-active --quiet "$service"; then
      log "$service is active"
    else
      warn "$service is not active"
    fi
    if systemctl is-enabled --quiet "$service"; then
      log "$service is enabled"
    else
      warn "$service is not enabled"
    fi
  done

  echo
  for group in "${SYSTEM_GROUPS[@]}"; do
    if id -nG "$USER" | tr ' ' '\n' | grep -Fxq "$group"; then
      log "$USER belongs to the $group group"
    else
      warn "$USER does not belong to the $group group"
    fi
  done

  for network in "${SYSTEM_NETWORKS[@]}"; do
    if command -v virsh &>/dev/null; then
      if sudo virsh net-info "$network"; then
        :
      else
        warn "Could not read the libvirt network '$network' status"
      fi
    else
      warn "virsh is not installed"
      break
    fi
  done

  echo
  echo -e "${BOLD}${WHITE}  Flatpak apps${R}"
  if command -v flatpak &>/dev/null; then
    for app in "${apps[@]}"; do
      if flatpak list --user --app --columns=application | grep -Fxq "$app"; then
        log "$app is installed"
      else
        warn "$app is not installed"
      fi
    done
  else
    warn "Flatpak is not installed"
  fi

  echo
  echo -e "${BOLD}${WHITE}  Portainer setup token log${R}"
  if journal=$(sudo journalctl -u portainer.service --no-pager); then
    if ! grep -F 'setup_token' <<<"$journal"; then
      warn "No Portainer setup_token entry found in the journal"
    fi
  else
    warn "Could not read the Portainer journal"
  fi
}

install_paru() {
  if ! command -v paru &>/dev/null; then
    warn "paru not found — installing..."
    echo
    git clone https://aur.archlinux.org/paru.git /tmp/paru
    pushd /tmp/paru >/dev/null
    makepkg -si --noconfirm
    popd >/dev/null
    rm -rf /tmp/paru
    log "paru installed."
    echo
  fi
}

install_pacman_packages() {
  local -a pkgs
  mapfile -t pkgs < <(load_packages "$PKG_DIR/pacman.txt")
  echo
  echo -e "${BOLD}${BLUE}  ┌─ Installing pacman packages ────────────────────┐${R}"
  echo -e "${BOLD}${BLUE}  │${R}  ${CYAN}${#pkgs[@]} packages  ›  sudo pacman -Syu${R}             ${BOLD}${BLUE}│${R}"
  echo -e "${BOLD}${BLUE}  └─────────────────────────────────────────────────┘${R}"
  echo
  sudo pacman -Syu --needed --noconfirm "${pkgs[@]}"
  echo
  log "Pacman packages installed successfully."
}

install_aur_packages() {
  local -a pkgs
  mapfile -t pkgs < <(load_packages "$PKG_DIR/aur.txt")
  echo
  echo -e "${BOLD}${BLUE}  ┌─ Installing AUR packages ───────────────────────┐${R}"
  echo -e "${BOLD}${BLUE}  │${R}  ${CYAN}${#pkgs[@]} packages  ›  paru -S${R}                      ${BOLD}${BLUE}│${R}"
  echo -e "${BOLD}${BLUE}  └─────────────────────────────────────────────────┘${R}"
  echo
  paru -S --needed --noconfirm "${pkgs[@]}"
  echo
  log "AUR packages installed successfully."
}

install_gnome_packages() {
  local -a pkgs
  mapfile -t pkgs < <(load_packages "$PKG_DIR/gnome.txt")
  echo
  echo -e "${BOLD}${BLUE}  ┌─ Installing GNOME packages ─────────────────────┐${R}"
  echo -e "${BOLD}${BLUE}  │${R}  ${CYAN}${#pkgs[@]} packages  ›  paru -S${R}                      ${BOLD}${BLUE}│${R}"
  echo -e "${BOLD}${BLUE}  └─────────────────────────────────────────────────┘${R}"
  echo
  paru -S --needed --noconfirm "${pkgs[@]}"
  echo
  log "GNOME packages installed successfully."
}

install_kde_packages() {
  local -a pkgs
  mapfile -t pkgs < <(load_packages "$PKG_DIR/kde.txt")
  echo
  echo -e "${BOLD}${BLUE}  ┌─ Installing KDE packages ───────────────────────┐${R}"
  echo -e "${BOLD}${BLUE}  │${R}  ${CYAN}${#pkgs[@]} packages  ›  paru -S${R}                      ${BOLD}${BLUE}│${R}"
  echo -e "${BOLD}${BLUE}  └─────────────────────────────────────────────────┘${R}"
  echo
  paru -S --needed --noconfirm "${pkgs[@]}"
  echo
  log "KDE packages installed successfully."
}

uninstall_packages() {
  local -a pkgs
  mapfile -t pkgs < <(load_packages "$PKG_DIR/uninstall.txt")
  echo
  echo -e "${BOLD}${YELLOW}  ┌─ Uninstalling packages ─────────────────────────┐${R}"
  echo -e "${BOLD}${YELLOW}  │${R}  ${CYAN}${#pkgs[@]} packages  ›  paru -R${R}                      ${BOLD}${YELLOW}│${R}"
  echo -e "${BOLD}${YELLOW}  └─────────────────────────────────────────────────┘${R}"
  echo
  paru -R --noconfirm "${pkgs[@]}"
  echo
  log "Packages removed successfully."
}

show_dry_run() {
  echo
  echo -e "${BOLD}${CYAN}  ┌─ Dry Run Preview ───────────────────────────────┐${R}"
  echo -e "${BOLD}${CYAN}  │${R}  No changes will be made.                        ${BOLD}${CYAN}│${R}"
  echo -e "${BOLD}${CYAN}  └─────────────────────────────────────────────────┘${R}"

  echo
  echo -e "  ${BOLD}${GREEN}Pacman packages${R}  ${GRAY}($(pkg_count "$PKG_DIR/pacman.txt"))${R}"
  divider
  load_packages "$PKG_DIR/pacman.txt" | pr -3 -t -w 80 | sed 's/^/  /'

  echo
  echo -e "  ${BOLD}${CYAN}AUR packages${R}  ${GRAY}($(pkg_count "$PKG_DIR/aur.txt"))${R}"
  divider
  load_packages "$PKG_DIR/aur.txt" | pr -2 -t -w 80 | sed 's/^/  /'

  echo
  echo -e "  ${BOLD}${BLUE}GNOME packages${R}  ${GRAY}($(pkg_count "$PKG_DIR/gnome.txt"))${R}"
  divider
  load_packages "$PKG_DIR/gnome.txt" | pr -2 -t -w 80 | sed 's/^/  /'

  echo
  echo -e "  ${BOLD}${BLUE}KDE packages${R}  ${GRAY}($(pkg_count "$PKG_DIR/kde.txt"))${R}"
  divider
  load_packages "$PKG_DIR/kde.txt" | pr -2 -t -w 80 | sed 's/^/  /'

  echo
  echo -e "  ${BOLD}${BLUE}Flatpak apps${R}  ${GRAY}($(pkg_count "$PKG_DIR/flatpak.txt"))${R}"
  divider
  load_packages "$PKG_DIR/flatpak.txt" | sed 's/^/  /'

  echo
  echo -e "  ${BOLD}${YELLOW}Packages to uninstall${R}  ${GRAY}($(pkg_count "$PKG_DIR/uninstall.txt"))${R}"
  divider
  load_packages "$PKG_DIR/uninstall.txt" | sed 's/^/  /'
  echo
}

# ── Entry ──────────────────────────────────────────────────────────────────────
check_sudo
install_paru
main_menu
