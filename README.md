# CachyOS + Niri + Noctalia (Nyxuri) System Backup & Dotfiles

Complete, reproducible backup of my CachyOS Linux workstation (AMD Ryzen 5 7500F + NVIDIA RTX 4060 + Niri Wayland compositor + Noctalia shell via Nyxuri).

---

## Stack Overview

| Layer | Software |
|---|---|
| **OS / Kernel** | CachyOS (`linux-cachyos` + `linux-cachyos-nvidia-open`) |
| **Display Manager** | `greetd` + `noctalia-greeter-session` |
| **Compositor** | `niri` (scrollable-tiling Wayland compositor) |
| **Desktop Shell** | `noctalia` (Material 3 / Nyxuri framework, capsule top bar, Orbit launcher, M3E wallpaper picker, Orbit translate) |
| **Terminal** | `kitty` (default, Windows-style Ctrl+C/V) & `alacritty` |
| **Shell & Prompt** | `fish` (`fisher`, `fzf.fish`, `autopair.fish`) + `starship` + `fastfetch` |
| **Cursor / Theming** | `phrolova-wuwa-cursors` (24px), Material You dynamic GTK3/GTK4/Kitty/Niri colors |
| **Audio** | PipeWire (`44.1kHz`–`384kHz` allowed rates) + WirePlumber + JamesDSP / EasyEffects |
| **Gaming / Media** | Steam (`proton-cachyos-slr`), MangoHud (`fps_only`), vkBasalt (ReShade shaders), MPV (Anime4K HQ shaders) |
| **Editors** | Zed (`noctalia` theme), Micro |

---

## How Everything Works Together

1. **Login (`greetd`)**: `/etc/greetd/config.toml` runs `noctalia-greeter-session -- --session niri`, logging straight into Niri on VT1.
2. **Niri Config Modular Layout (`~/.config/niri/config.kdl`)**:
   - `monitor.kdl` — display output settings
   - `effects.kdl` — symlink pointing to `effects_normal.kdl` or `effects_eyecare.kdl` (toggled via `Mod+N`)
   - `input__custom__.kdl` — keyboard (`numlock`), mouse (`accel-speed -0.72`), touchpad (`tap`, `natural-scroll`, `dwt`, `dwtp`), hot-corners off
   - `layout.kdl`, `glow.kdl`, `animations.kdl`, `rules.kdl`, `binds.kdl`
   - `__custom__.kdl` — personal overrides preserved across Nyxuri updates (Dunder Protocol)
3. **Startup Flow (`spawn-at-startup`)**:
   - `~/.config/niri/scripts/session-shell.sh` cleans up stale scopes and launches `noctalia` (or custom Nyxuri shell).
   - `fcitx5 -d` starts input method support.
   - `~/.config/niri/scripts/toggle-eyecare.sh --sync` restores your last Eye-Care state (`wlsunset` + effects symlink).
4. **Shell Action Gateway (`~/.config/niri/scripts/shell-action.sh`)**:
   - Decouples Niri keybinds from Noctalia UI actions (`launcher`, `session`, `settings`, `clipboard`, `lock`, `wallpaper-picker`, `wallpaper-random`, `radial-launcher`, `translate`).
5. **Noctalia Custom Tools (`~/.config/noctalia/tools/`)**:
   - `orbit-launcher.py` (`Mod+A` / `Mod+MouseForward`) — radial launcher customized via `orbit-items__custom__.toml`
   - `orbit-translate.py` (`Alt+E`) — translates PRIMARY text selection using `orbit-translate__custom__.toml`
   - `wallpaper-picker.py` (`Mod+W`) — static & live (`mpvpaper`) wallpaper picker with Material You palette hooks (`wallpaper-hook.sh`, `mpvpaper-sync.sh`)

See **[KEYBINDS.md](KEYBINDS.md)** for the full table of every keyboard and mouse shortcut.

---

## Repository Structure

```text
cachyos-dotfiles/
├── install.sh           # Interactive or flag-driven full restore script
├── sync.sh              # Pulls current live configs & package lists back into this repo
├── KEYBINDS.md          # Complete Niri + Noctalia + Kitty keybind cheatsheet
├── dotfiles/            # Sanitized mirror of $HOME (.bashrc, .zshrc, .config/*, cursors)
├── packages/
│   ├── pkglist-native.txt      # Explicit pacman packages
│   ├── pkglist-aur.txt         # Explicit AUR packages
│   ├── flatpak-apps.txt        # Installed Flatpak apps
│   ├── services-system.txt     # Enabled system services snapshot
│   ├── services-user.txt       # Enabled user services snapshot
│   └── local-bin-inventory.txt # Reference list of ~/.local/bin tools
└── system/
    ├── etc/                    # greetd, pacman.conf, mkinitcpio.conf, udev, modprobe, fstab.reference
    ├── kernel-cmdline.txt      # Reference /proc/cmdline
    └── hardware-snapshot.txt   # CPU/GPU/RAM/disk layout snapshot
```

> **Security**: No SSH private keys, GPG keys, browser profiles, API tokens, wallet data, or shell history are stored in this repository.

---

## Disaster Recovery (Fresh CachyOS Install)

If you ever wipe or lose the machine:

1. **Install CachyOS** (base/minimal or Niri edition) with `linux-cachyos` and `nvidia-open` drivers.
2. **Clone this repository**:
   ```bash
   sudo pacman -S --needed git github-cli
   gh auth login
   git clone https://github.com/AMVZEN/cachyos-dotfiles.git ~/cachyos-dotfiles
   cd ~/cachyos-dotfiles
   ```
3. **Run the installer**:
   - Interactive mode (recommended):
     ```bash
     ./install.sh
     ```
   - Or restore everything automatically:
     ```bash
     ./install.sh --all
     ```
   - Or preview first without touching disk:
     ```bash
     ./install.sh --all --dry-run
     ```
   - Individual stages: `--packages`, `--dotfiles`, `--system`, `--services`.
4. **Optional post-install steps**:
   - Set default shell to Fish: `chsh -s /usr/bin/fish`
   - Restore extra NTFS mounts (`/mnt/Games`, `/mnt/Games2`) by checking UUIDs with `lsblk -f` against `system/etc/fstab.reference`.
   - Clone upstream Nyxuri if you want framework updates:
     ```bash
     git clone https://github.com/ech678/Nyxuri.git ~/Nyxuri
     ```
   - Reboot into `greetd` $\to$ Niri + Noctalia.

---

## Keeping This Backup Up to Date

Whenever you tweak keybinds, install new packages, or change themes:

```bash
cd ~/cachyos-dotfiles
./sync.sh
git add -A
git commit -m "chore: sync dotfiles and package lists"
git push
```
