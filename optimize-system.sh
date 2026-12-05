#!/usr/bin/env bash
set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Re-running with sudo..."
    exec sudo -E bash "$0" "$@"
fi

log()  { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

ask_yn() {
    local prompt="$1" default="${2:-N}" ans
    if [ "$default" = "Y" ]; then
        read -rp "$prompt [Y/n]: " ans
        [[ "${ans,,}" != n* ]]
    else
        read -rp "$prompt [y/N]: " ans
        [[ "${ans,,}" == y* ]]
    fi
}

echo "================================================================"
echo " CachyOS Performance, Latency & Bug-Fix Optimizer"
echo "================================================================"

# 1. Enable sched_ext (scx_loader + scx_lavd)
if command -v scx_loader >/dev/null 2>&1 && command -v scx_lavd >/dev/null 2>&1; then
    log "Configuring scx_loader with scx_lavd (Auto mode)..."
    cat > /etc/scx_loader.toml <<'EOF'
default_sched = "scx_lavd"
default_mode = "Auto"
EOF
    systemctl enable --now scx_loader.service
    sleep 1
    if command -v scxctl >/dev/null 2>&1; then
        scxctl start --sched lavd --mode auto >/dev/null 2>&1 || true
        log "Active sched_ext status: $(scxctl get 2>/dev/null || cat /sys/kernel/sched_ext/root/ops 2>/dev/null || echo 'starting')"
    fi
else
    warn "scx_loader or scx_lavd not found; skipping sched_ext setup."
fi

# 2. Enable NVIDIA persistence + suspend/resume/hibernate services
log "Enabling NVIDIA persistence and power-management services..."
for svc in nvidia-persistenced.service nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service; do
    if systemctl list-unit-files "$svc" >/dev/null 2>&1; then
        systemctl enable "$svc"
    fi
done
systemctl start nvidia-persistenced.service 2>/dev/null || true

# 3. Remove broken Intel RAPL udev rule on AMD CPU
if [ -f /etc/udev/rules.d/99-powercap.rules ]; then
    log "Removing broken Intel RAPL udev rule (/etc/udev/rules.d/99-powercap.rules)..."
    rm -f /etc/udev/rules.d/99-powercap.rules
    udevadm control --reload-rules
fi

# 4. Fix wireless regulatory domain (PK)
if [ -f /etc/conf.d/wireless-regdom ]; then
    if ! grep -q '^WIRELESS_REGDOM="PK"' /etc/conf.d/wireless-regdom; then
        log "Setting wireless regulatory domain to PK in /etc/conf.d/wireless-regdom..."
        if grep -q '^#WIRELESS_REGDOM="PK"' /etc/conf.d/wireless-regdom; then
            sed -i 's/^#WIRELESS_REGDOM="PK"/WIRELESS_REGDOM="PK"/' /etc/conf.d/wireless-regdom
        else
            echo 'WIRELESS_REGDOM="PK"' >> /etc/conf.d/wireless-regdom
        fi
    fi
    iw reg set PK 2>/dev/null || true
fi

# 5. Disable bluetooth.service if no Bluetooth hardware is detected
if ! rfkill list 2>/dev/null | grep -qi bluetooth; then
    log "No Bluetooth hardware detected; disabling bluetooth.service..."
    systemctl disable --now bluetooth.service 2>/dev/null || true
fi

# 6. Disable NetworkManager-wait-online.service to avoid boot delays
if systemctl is-enabled NetworkManager-wait-online.service >/dev/null 2>&1; then
    log "Disabling NetworkManager-wait-online.service..."
    systemctl disable NetworkManager-wait-online.service
fi

# 7. Fix mDNS conflict between systemd-resolved and avahi-daemon
log "Resolving mDNS conflict (disabling MulticastDNS in systemd-resolved)..."
mkdir -p /etc/systemd/resolved.conf.d
cat > /etc/systemd/resolved.conf.d/10-no-mdns.conf <<'EOF'
[Resolve]
MulticastDNS=no
EOF
systemctl restart systemd-resolved.service

# 8. Enable CheckSpace in /etc/pacman.conf
if [ -f /etc/pacman.conf ] && grep -q '^#CheckSpace' /etc/pacman.conf; then
    log "Enabling CheckSpace in /etc/pacman.conf..."
    sed -i 's/^#CheckSpace/CheckSpace/' /etc/pacman.conf
fi

# 9. Interactive: Fix 5-hour Windows dual-boot clock jump
echo ""
if ask_yn "Fix 5-hour boot clock jump for Windows dual-boot (timedatectl set-local-rtc 1)?" Y; then
    timedatectl set-local-rtc 1 --adjust-system-clock
    log "RTC set to local time."
fi

# 10. Interactive: Trim heavy background daemons at boot
echo ""
echo "--- Optional Background Services (can still be started manually anytime) ---"
for item in \
    "proton.VPN.service:Proton VPN daemon (~224 MB RAM)" \
    "nym-vpnd.service:NymVPN daemon (~201 MB RAM)" \
    "tailscaled.service:Tailscale daemon (~60 MB RAM)" \
    "cups.service:CUPS printing daemon" \
    "avahi-daemon.service:Avahi local network discovery"; do
    svc="${item%%:*}"
    desc="${item#*:}"
    if systemctl is-enabled "$svc" >/dev/null 2>&1; then
        if ask_yn "Disable $svc ($desc) from auto-starting at boot?" N; then
            systemctl disable --now "$svc" 2>/dev/null || true
            if [ "$svc" = "cups.service" ]; then
                systemctl disable --now cups.path cups.socket 2>/dev/null || true
            elif [ "$svc" = "avahi-daemon.service" ]; then
                systemctl disable --now avahi-daemon.socket 2>/dev/null || true
            fi
            log "Disabled $svc."
        fi
    fi
done

if [ -f /etc/modules-load.d/droidcam.conf ]; then
    if ask_yn "Disable droidcam auto-loaded kernel modules (removes phantom Loopback audio device)?" N; then
        mv /etc/modules-load.d/droidcam.conf /etc/modules-load.d/droidcam.conf.disabled
        log "Disabled /etc/modules-load.d/droidcam.conf (takes effect next reboot)."
    fi
fi

# 11. Interactive: System update
echo ""
if ask_yn "Run full CachyOS package update now (pacman -Syu)?" N; then
    pacman -Syu
fi

echo ""
log "System optimization complete!"
echo "----------------------------------------------------------------"
echo "Manual hardware/dual-boot follow-ups:"
echo "  1. BIOS (AM5): Enable 'Memory Context Restore' to cut the 39.6s firmware POST."
echo "  2. Windows: Run 'chkdsk /f' on Games & Games2 drives and disable Fast Startup."
echo "  3. Bootloader: 'clearcpuid=514' is in /proc/cmdline (taints kernel)."
echo "     Keep it only if needed for Proton DRM workarounds; otherwise remove it."
echo "----------------------------------------------------------------"
