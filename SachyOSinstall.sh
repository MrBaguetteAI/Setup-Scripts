#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# CachyOS Application Installation Script
# ==========================================

# Check operating system
if [[ ! -f /etc/os-release ]]; then
    echo "Cannot identify operating system."
    exit 1
fi

source /etc/os-release

if [[ "${ID:-}" != "cachyos" ]]; then
    echo "This script is intended for CachyOS."
    exit 1
fi

# Check internet connection
if ! ping -c 1 -W 3 archlinux.org &>/dev/null; then
    echo "No internet connection detected."
    exit 1
fi

echo "=========================================="
echo "       CACHYOS APPLICATION INSTALLER"
echo "=========================================="

# Check sudo privileges
sudo -v

# Keep sudo alive during installation
while true; do
    sudo -n true
    sleep 60
    kill -0 "$$" || exit
done 2>/dev/null &

SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT

# ==========================================
# 1. Update system
# ==========================================

echo ""
echo "[1/5] Updating system..."

sudo pacman -Syu --noconfirm

# ==========================================
# 2. Install official packages
# ==========================================

echo ""
echo "[2/5] Installing applications..."

PACKAGES=(
    neovim
    firefox
    brave-bin
    obsidian
    btop
    fish
    fastfetch
    yazi
    gcc
    git
    git-lfs
    ghostty
)

FAILED=()

for package in "${PACKAGES[@]}"; do
    echo ""
    echo "Installing: $package"

    if sudo pacman -S --needed --noconfirm "$package"; then
        echo "[SUCCESS] $package"
    else
        echo "[FAILED] $package"
        FAILED+=("$package")
    fi
done

# ==========================================
# 3. Install AUR helper
# ==========================================

echo ""
echo "[3/5] Preparing AUR helper..."

if ! command -v yay &>/dev/null; then
    sudo pacman -S --needed yay
fi

# ==========================================
# 4. Install Google Chrome
# ==========================================

echo ""
echo "[4/5] Installing Google Chrome..."

if yay -S --needed google-chrome; then
    echo "[SUCCESS] Google Chrome installed."
else
    echo "[FAILED] Google Chrome installation failed."
    FAILED+=("google-chrome")
fi

# ==========================================
# 5. Configure Git LFS
# ==========================================

echo ""
echo "[5/5] Configuring Git LFS..."

git lfs install

# ==========================================
# Installation summary
# ==========================================

echo ""
echo "=========================================="
echo "          INSTALLATION SUMMARY"
echo "=========================================="

if [[ ${#FAILED[@]} -eq 0 ]]; then
    echo "All applications installed successfully!"
else
    echo "Some installations failed:"
    printf ' - %s\n' "${FAILED[@]}"
fi

echo ""
echo "Git LFS initialized."
echo ""
echo "Installation process completed!"
echo "=========================================="
