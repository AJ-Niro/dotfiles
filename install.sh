#!/usr/bin/env bash
# Install the packages these dotfiles need (Arch Linux).
set -euo pipefail

# Official repo packages
PACMAN_PKGS=(
	# Core tooling
	base-devel git stow curl unzip

	# Login, network, bluetooth, power
	ly
	networkmanager network-manager-applet
	bluez bluez-utils bluetui
	power-profiles-daemon

	# Hyprland desktop
	hyprland hyprpaper hyprlock hypridle
	hyprpolkitagent
	xdg-desktop-portal-hyprland xdg-desktop-portal-gtk xdg-user-dirs
	qt5-wayland qt6-wayland
	quickshell swaync rofi kitty flameshot grim
	wl-clipboard wl-clip-persist

	# Apps
	nautilus gvfs gvfs-mtp file-roller
	firefox pavucontrol wiremix mpv

	# Audio, brightness, media keys
	pipewire pipewire-pulse pipewire-alsa pipewire-jack wireplumber
	sof-firmware
	brightnessctl playerctl

	# Shell
	zsh fzf zoxide tmux btop

	# Neovim (LazyVim + Mason requirements)
	neovim ripgrep fd lazygit gcc make nodejs npm python

	# Fonts
	ttf-cascadia-code-nerd
	noto-fonts noto-fonts-emoji noto-fonts-cjk
)

# CPU microcode
if grep -q GenuineIntel /proc/cpuinfo; then
	PACMAN_PKGS+=(intel-ucode)
elif grep -q AuthenticAMD /proc/cpuinfo; then
	PACMAN_PKGS+=(amd-ucode)
fi

# GPU drivers (PCI display class 0x03xxxx)
PACMAN_PKGS+=(mesa)
for dev in /sys/bus/pci/devices/*; do
	[[ "$(cat "$dev/class")" == 0x03* ]] || continue
	case "$(cat "$dev/vendor")" in
		0x1002) PACMAN_PKGS+=(vulkan-radeon) ;;
		0x8086) PACMAN_PKGS+=(vulkan-intel) ;;
		0x10de) PACMAN_PKGS+=(nvidia-open) ;; # Turing (GTX 16xx / RTX 20xx) or newer
	esac
done

# AUR packages
AUR_PKGS=(
	kanata
	hyprwhspr
	oh-my-posh-bin
	localsend-bin
	wlctl-bin
)

# 1. Official packages
sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}"

# 2. Bootstrap paru if missing
if ! command -v paru >/dev/null 2>&1; then
	tmp="$(mktemp -d)"
	git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
	(cd "$tmp/paru-bin" && makepkg -si --noconfirm)
	rm -rf "$tmp"
fi

# 3. AUR packages
paru -S --needed --skipreview "${AUR_PKGS[@]}"

# 4. System services
sudo systemctl disable getty@tty2.service # ly takes over tty2
sudo systemctl enable ly@tty2.service NetworkManager.service bluetooth.service power-profiles-daemon.service
xdg-user-dirs-update

# 5. Dark theme (GTK4/libadwaita, Firefox and websites follow color-scheme; GTK3 needs gtk-theme)
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'

# 6. Symlink the dotfiles into $HOME
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# systemd ignores symlinked drop-in directories, so create them first and let
# stow link only the files inside
mkdir -p "$HOME/.config/systemd/user/xdg-desktop-portal-gtk.service.d"
stow --dir="$DOTFILES_DIR" --target="$HOME" --restow .
