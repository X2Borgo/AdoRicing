#!/usr/bin/env bash

set -euo pipefail

REPO_URL="https://github.com/X2Borgo/AdoRicing.git"
INSTALL_DIR="$HOME/Desktop/AdoRicing"

info() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mWarning: %s\033[0m\n' "$*" >&2; }
die() { printf '\033[1;31mError: %s\033[0m\n' "$*" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }
cleanup_paru_build() {
    if [[ -n "${paru_build_dir:-}" && -d "$paru_build_dir" ]]; then
        rm -r -- "$paru_build_dir"
    fi
}

[[ "$(id -u)" -ne 0 ]] || die "Run this as your regular user; the script uses sudo for system changes."
has pacman || die "pacman was not found. This bootstrap supports Arch Linux and CachyOS."
has sudo || die "sudo is required for system package and service setup."

info "Installing system packages"
sudo pacman -Syu --needed --noconfirm
sudo pacman -S --needed --noconfirm \
    hyprland waybar kitty sddm qt6-svg qt6-declarative qt5-quickcontrols2 \
    zsh starship fastfetch ttf-jetbrains-mono-nerd wl-clipboard grim slurp \
    polkit-kde-agent xdg-desktop-portal-hyprland pipewire wireplumber \
    networkmanager blueman git github-cli docker docker-compose nodejs npm go \
    python uv tailscale openssh ripgrep fd jq tmux curl unzip jq pciutils

if pacman -Si rofi-wayland >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm rofi-wayland
elif pacman -Si rofi >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm rofi
else
    warn "Neither rofi-wayland nor rofi is available in enabled pacman repositories."
fi

if pacman -Si cachyos-gaming-meta >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm cachyos-gaming-meta
else
    info "CachyOS gaming meta package unavailable; installing the standard gaming stack"
    sudo pacman -S --needed --noconfirm steam gamemode lib32-gamemode mangohud gamescope
fi

if has lspci && lspci | grep -qi 'NVIDIA'; then
    info "NVIDIA GPU detected; installing PRIME offload support"
    if pacman -Si nvidia-prime >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm nvidia-prime
    else
        warn "nvidia-prime is not available in enabled pacman repositories; install the matching NVIDIA driver/offload package for this kernel."
    fi
else
    info "No NVIDIA GPU detected; skipping nvidia-prime"
fi

if ! has paru && ! has yay; then
    info "Installing paru AUR helper"
    sudo pacman -S --needed --noconfirm base-devel
    paru_build_dir="$(mktemp -d)"
    trap cleanup_paru_build EXIT
    git clone https://aur.archlinux.org/paru.git "$paru_build_dir/paru"
    (cd "$paru_build_dir/paru" && makepkg -si --noconfirm)
    cleanup_paru_build
    trap - EXIT
fi

aur_helper="paru"
has paru || aur_helper="yay"
for aur_package in zed quickshell dank-material-shell zen-browser-bin; do
    if pacman -Si "$aur_package" >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm "$aur_package"
    elif "$aur_helper" -Si "$aur_package" >/dev/null 2>&1; then
        "$aur_helper" -S --needed --noconfirm "$aur_package"
    else
        case "$aur_package" in
            dank-material-shell) warn "AUR package '$aur_package' was not found; DMS can be installed from https://github.com/AvengeMedia/DankMaterialShell." ;;
            quickshell) warn "AUR/package entry '$aur_package' was not found; Quickshell is needed for the configured shell runtime." ;;
            zen-browser-bin) warn "AUR package '$aur_package' was not found; Zen Browser can be installed separately." ;;
            *) warn "Package '$aur_package' was not found in enabled repos or AUR; continuing." ;;
        esac
    fi
done

info "Enabling system services"
sudo systemctl enable sddm.service docker.service tailscaled.service sshd.service NetworkManager.service
sudo usermod -aG docker "$USER"

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    info "Installing Oh My Zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        --unattended --keep-zshrc
else
    info "Oh My Zsh is already installed"
fi

mkdir -p "$HOME/Desktop"
if [[ -d "$INSTALL_DIR/.git" ]]; then
    info "Updating existing AdoRicing checkout"
    if [[ -z "$(git -C "$INSTALL_DIR" status --porcelain)" ]]; then
        git -C "$INSTALL_DIR" pull --ff-only
    else
        warn "$INSTALL_DIR has local changes; leaving it untouched. Review it and update manually."
    fi
elif [[ -e "$INSTALL_DIR" || -L "$INSTALL_DIR" ]]; then
    die "$INSTALL_DIR exists but is not a Git checkout; move it aside and rerun."
else
    info "Cloning AdoRicing into $INSTALL_DIR"
    git clone "$REPO_URL" "$INSTALL_DIR"
fi

info "Installing AdoRicing configuration and SDDM theme"
(cd "$INSTALL_DIR" && ./install.sh --hyprland --sddm)

cat <<'CHECKLIST'

Bootstrap complete. Next:
  1. Reboot, choose the Hyprland session in SDDM, and sign in.
  2. Run: sudo tailscale up
  3. Run: gh auth login
  4. In Steam, install Albion Online and set its launch option to:
     prime-run gamemoderun %command%

On hybrid laptops the desktop stays on the integrated GPU; prime-run offloads
Albion Online and other demanding apps to NVIDIA when available.
Log out and back in for the docker group change to take effect.
CHECKLIST
