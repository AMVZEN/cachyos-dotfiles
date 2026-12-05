#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[+] Syncing live dotfiles, packages, and system snapshots into $REPO_DIR..."

cp -a "$HOME/.bashrc" "$HOME/.zshrc" "$REPO_DIR/dotfiles/"

for d in niri noctalia kitty alacritty fish fastfetch btop qt5ct qt6ct fcitx5 zed pipewire xdg-desktop-portal MangoHud vkBasalt mpv easyeffects jamesdsp autostart; do
    if [ -d "$HOME/.config/$d" ]; then
        rm -rf "$REPO_DIR/dotfiles/.config/$d"
        cp -a "$HOME/.config/$d" "$REPO_DIR/dotfiles/.config/"
    fi
done

mkdir -p "$REPO_DIR/dotfiles/.config/gtk-3.0" "$REPO_DIR/dotfiles/.config/gtk-4.0" "$REPO_DIR/dotfiles/.config/micro" "$REPO_DIR/dotfiles/.config/nyxuri"
cp -a "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/gtk.css" "$REPO_DIR/dotfiles/.config/gtk-3.0/" 2>/dev/null || true
cp -a "$HOME/.config/gtk-4.0/settings.ini" "$HOME/.config/gtk-4.0/gtk.css" "$REPO_DIR/dotfiles/.config/gtk-4.0/" 2>/dev/null || true
rm -rf "$REPO_DIR/dotfiles/.config/micro"/*
cp -a "$HOME/.config/micro/settings.json" "$HOME/.config/micro/bindings.json" "$HOME/.config/micro/colorschemes" "$HOME/.config/micro/syntax" "$REPO_DIR/dotfiles/.config/micro/" 2>/dev/null || true
rm -rf "$REPO_DIR/dotfiles/.config/nyxuri/presets"
cp -a "$HOME/.config/nyxuri/presets" "$REPO_DIR/dotfiles/.config/nyxuri/" 2>/dev/null || true
cp -a "$HOME/.config/starship.toml" "$HOME/.config/mimeapps.list" "$HOME/.config/user-dirs.dirs" "$REPO_DIR/dotfiles/.config/" 2>/dev/null || true

if [ -d "$HOME/.local/share/icons/phrolova-wuwa-cursors" ]; then
    rm -rf "$REPO_DIR/dotfiles/.local/share/icons/phrolova-wuwa-cursors"
    cp -a "$HOME/.local/share/icons/phrolova-wuwa-cursors" "$REPO_DIR/dotfiles/.local/share/icons/"
fi

# Strip caches, backups, nested .git, and machine-specific files
rm -f "$REPO_DIR/dotfiles/.config/niri/config.kdl.bak"*
rm -f "$REPO_DIR/dotfiles/.config/fish/fish_variables"
if [ -L "$HOME/.config/niri/effects.kdl" ]; then
    target_base="$(basename "$(readlink "$HOME/.config/niri/effects.kdl")")"
    ln -sfn "$target_base" "$REPO_DIR/dotfiles/.config/niri/effects.kdl"
fi
find "$REPO_DIR/dotfiles" -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true
find "$REPO_DIR/dotfiles" -name "*.pyc" -delete 2>/dev/null || true
find "$REPO_DIR/dotfiles" -name ".git" -exec rm -rf {} + 2>/dev/null || true

# Refresh package & service manifests
pacman -Qenq | sort > "$REPO_DIR/packages/pkglist-native.txt"
pacman -Qemq | sort > "$REPO_DIR/packages/pkglist-aur.txt"
flatpak list --app --columns=application 2>/dev/null | sort > "$REPO_DIR/packages/flatpak-apps.txt" || true
systemctl list-unit-files --state=enabled --no-legend --no-pager | awk '{print $1}' | sort > "$REPO_DIR/packages/services-system.txt"
systemctl --user list-unit-files --state=enabled --no-legend --no-pager | awk '{print $1}' | sort > "$REPO_DIR/packages/services-user.txt"
ls -la "$HOME/.local/bin" > "$REPO_DIR/packages/local-bin-inventory.txt"

# Refresh /etc snapshots
cp -a /etc/greetd/config.toml "$REPO_DIR/system/etc/greetd/" 2>/dev/null || true
cp -a /etc/pacman.conf "$REPO_DIR/system/etc/" 2>/dev/null || true
cp -a /etc/fstab "$REPO_DIR/system/etc/fstab.reference" 2>/dev/null || true
cp -a /etc/mkinitcpio.conf "$REPO_DIR/system/etc/" 2>/dev/null || true
cp -a /etc/modprobe.d/* "$REPO_DIR/system/etc/modprobe.d/" 2>/dev/null || true
cp -a /etc/modules-load.d/* "$REPO_DIR/system/etc/modules-load.d/" 2>/dev/null || true
cp -a /etc/udev/rules.d/* "$REPO_DIR/system/etc/udev/rules.d/" 2>/dev/null || true
cat /proc/cmdline > "$REPO_DIR/system/kernel-cmdline.txt"

cd "$REPO_DIR"
git status -s
echo "[+] Sync complete. Review changes, then commit and push:"
echo "    git add -A && git commit -m 'chore: sync dotfiles' && git push"
