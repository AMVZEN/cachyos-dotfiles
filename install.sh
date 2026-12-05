#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
DO_PACKAGES=0
DO_DOTFILES=0
DO_SYSTEM=0
DO_SERVICES=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Restore CachyOS + Niri + Noctalia (Nyxuri) dotfiles, packages, and services.

Options:
  --all         Run packages + dotfiles + services + system configs
  --packages    Install native (pacman), AUR (paru), and Flatpak packages
  --dotfiles    Restore ~/.config, ~/.bashrc, ~/.zshrc, and cursor theme (backs up existing)
  --services    Enable system and user systemd services
  --system      Restore /etc/greetd, udev, and modprobe configs (does NOT overwrite /etc/fstab)
  --dry-run     Print actions without modifying anything
  -h, --help    Show this help message

Running with no arguments starts an interactive prompt.
EOF
}

log()  { printf '\033[1;34m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
run()  {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run] %s\n' "$*"
    else
        eval "$@"
    fi
}

if [ $# -eq 0 ]; then
    echo "CachyOS + Niri + Noctalia Dotfiles Installer"
    echo "--------------------------------------------"
    read -rp "1) Install native, AUR, and Flatpak packages? [y/N]: " ans
    [[ "${ans,,}" == y* ]] && DO_PACKAGES=1
    read -rp "2) Restore dotfiles, keybinds, scripts, and cursors? [Y/n]: " ans
    [[ "${ans,,}" != n* ]] && DO_DOTFILES=1
    read -rp "3) Restore /etc system configs (greetd, udev, modprobe)? [y/N]: " ans
    [[ "${ans,,}" == y* ]] && DO_SYSTEM=1
    read -rp "4) Enable systemd system & user services? [y/N]: " ans
    [[ "${ans,,}" == y* ]] && DO_SERVICES=1
else
    while [ $# -gt 0 ]; do
        case "$1" in
            --all)      DO_PACKAGES=1; DO_DOTFILES=1; DO_SYSTEM=1; DO_SERVICES=1 ;;
            --packages) DO_PACKAGES=1 ;;
            --dotfiles) DO_DOTFILES=1 ;;
            --system)   DO_SYSTEM=1 ;;
            --services) DO_SERVICES=1 ;;
            --dry-run)  DRY_RUN=1 ;;
            -h|--help)  usage; exit 0 ;;
            *)          echo "Unknown option: $1"; usage; exit 1 ;;
        esac
        shift
    done
fi

install_packages() {
    log "Updating system and installing native packages..."
    run "sudo pacman -Syu --needed --noconfirm \$(grep -vE '^\s*(#|$)' '$REPO_DIR/packages/pkglist-native.txt' | tr '\n' ' ')"

    if ! command -v paru >/dev/null 2>&1; then
        log "paru not found; installing paru from repos or AUR..."
        if pacman -Si paru >/dev/null 2>&1; then
            run "sudo pacman -S --needed --noconfirm paru"
        else
            run "sudo pacman -S --needed --noconfirm base-devel git"
            run "git clone https://aur.archlinux.org/paru-bin.git /tmp/paru-bin && (cd /tmp/paru-bin && makepkg -si --noconfirm) && rm -rf /tmp/paru-bin"
        fi
    fi

    if [ -s "$REPO_DIR/packages/pkglist-aur.txt" ]; then
        log "Installing AUR packages via paru..."
        run "paru -S --needed --noconfirm \$(grep -vE '^\s*(#|$)' '$REPO_DIR/packages/pkglist-aur.txt' | tr '\n' ' ')"
    fi

    if command -v flatpak >/dev/null 2>&1 && [ -s "$REPO_DIR/packages/flatpak-apps.txt" ]; then
        log "Installing Flatpak applications..."
        run "flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo"
        while IFS= read -r app; do
            [ -n "$app" ] && run "flatpak install -y flathub '$app'"
        done < "$REPO_DIR/packages/flatpak-apps.txt"
    fi
}

backup_target() {
    local target="$1"
    if [ -e "$target" ] || [ -L "$target" ]; then
        local rel="${target#"$HOME"/}"
        local dest="$BACKUP_DIR/$rel"
        run "mkdir -p '$(dirname "$dest")'"
        run "cp -a '$target' '$dest'"
    fi
}

restore_dotfiles() {
    log "Backing up existing configs to $BACKUP_DIR (if present)..."

    for f in .bashrc .zshrc; do
        if [ -f "$REPO_DIR/dotfiles/$f" ]; then
            backup_target "$HOME/$f"
            run "cp -a '$REPO_DIR/dotfiles/$f' '$HOME/$f'"
        fi
    done

    run "mkdir -p '$HOME/.config' '$HOME/.local/share/icons' '$HOME/Pictures/Screenshots'"

    for item in "$REPO_DIR"/dotfiles/.config/*; do
        local name
        name="$(basename "$item")"
        backup_target "$HOME/.config/$name"
        run "rm -rf '$HOME/.config/$name'"
        run "cp -a '$item' '$HOME/.config/$name'"
    done

    if [ -d "$REPO_DIR/dotfiles/.local/share/icons/phrolova-wuwa-cursors" ]; then
        backup_target "$HOME/.local/share/icons/phrolova-wuwa-cursors"
        run "rm -rf '$HOME/.local/share/icons/phrolova-wuwa-cursors'"
        run "cp -a '$REPO_DIR/dotfiles/.local/share/icons/phrolova-wuwa-cursors' '$HOME/.local/share/icons/'"
    fi

    # Ensure all helper scripts are executable
    log "Setting executable permissions on Niri and Noctalia scripts..."
    run "find '$HOME/.config/niri/scripts' -type f \\( -name '*.sh' -o -name '*.py' \\) -exec chmod +x {} + 2>/dev/null || true"
    run "find '$HOME/.config/noctalia' -maxdepth 2 -type f \\( -name '*.sh' -o -name '*.py' \\) -exec chmod +x {} + 2>/dev/null || true"

    # Keep relative symlinks valid for any username
    if [ -f "$HOME/.config/niri/effects_normal.kdl" ] && [ ! -e "$HOME/.config/niri/effects.kdl" ]; then
        run "ln -sfn effects_normal.kdl '$HOME/.config/niri/effects.kdl'"
    fi
    if [ -f "$HOME/.config/kitty/themes/noctalia.conf" ]; then
        run "ln -sfn themes/noctalia.conf '$HOME/.config/kitty/current-theme.conf'"
    fi

    # Optional: clone Nyxuri upstream so `nyxuri` CLI works if desired
    if [ ! -d "$HOME/Nyxuri" ]; then
        warn "Upstream Nyxuri framework is not in ~/Nyxuri. Clone it later if you want Nyxuri updates:"
        warn "  git clone https://github.com/ech678/Nyxuri.git ~/Nyxuri"
    fi

    log "Dotfiles restored. Backup saved at: $BACKUP_DIR"
}

restore_system() {
    log "Restoring system configs under /etc (skipping /etc/fstab for safety)..."

    if [ -f "$REPO_DIR/system/etc/greetd/config.toml" ]; then
        run "sudo mkdir -p /etc/greetd"
        run "sudo cp -a '$REPO_DIR/system/etc/greetd/config.toml' /etc/greetd/config.toml"
    fi

    if [ -d "$REPO_DIR/system/etc/udev/rules.d" ]; then
        for f in "$REPO_DIR"/system/etc/udev/rules.d/*; do
            [ -f "$f" ] || continue
            # Skip broken intel-rapl rule on AMD CPUs
            if [ "$(basename "$f")" = "99-powercap.rules" ]; then
                warn "Skipping 99-powercap.rules (Intel RAPL rule not needed on AMD)"
                continue
            fi
            run "sudo cp -a '$f' /etc/udev/rules.d/"
        done
        run "sudo udevadm control --reload-rules"
    fi

    warn "Reference files NOT auto-applied (review manually before copying):"
    warn "  - $REPO_DIR/system/etc/fstab.reference (check disk UUIDs with lsblk -f)"
    warn "  - $REPO_DIR/system/etc/pacman.conf"
    warn "  - $REPO_DIR/system/etc/mkinitcpio.conf"
    warn "  - $REPO_DIR/system/etc/modprobe.d/ and modules-load.d/"
    warn "  - $REPO_DIR/system/kernel-cmdline.txt"
}

enable_services() {
    log "Enabling core system services..."
    local core_services=(
        greetd.service
        NetworkManager.service
        systemd-resolved.service
        systemd-timesyncd.service
        systemd-oomd.service
        ananicy-cpp.service
        ufw.service
        fstrim.timer
        cachyos-rate-mirrors.timer
    )
    for svc in "${core_services[@]}"; do
        if systemctl list-unit-files "$svc" >/dev/null 2>&1; then
            run "sudo systemctl enable '$svc'"
        fi
    done

    log "Enabling core user services..."
    local user_services=(
        pipewire.socket
        pipewire-pulse.socket
        wireplumber.service
        xdg-user-dirs.service
        gnome-keyring-daemon.socket
    )
    for svc in "${user_services[@]}"; do
        run "systemctl --user enable '$svc' 2>/dev/null || true"
    done

    warn "Optional services (enable only if you use them):"
    warn "  scx_loader.service, nvidia-persistenced.service, nvidia-{suspend,resume,hibernate}.service"
    warn "  tailscaled.service, proton.VPN.service, nym-vpnd.service, cups.service, avahi-daemon.service"
}

[ "$DO_PACKAGES" -eq 1 ] && install_packages
[ "$DO_DOTFILES" -eq 1 ] && restore_dotfiles
[ "$DO_SYSTEM" -eq 1 ]   && restore_system
[ "$DO_SERVICES" -eq 1 ] && enable_services

log "All requested steps finished!"
log "Tip: Inside Niri, reload config anytime with Mod+Shift+R or log out and back in."
