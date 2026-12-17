#!/bin/bash
# Builds JellyfinOS.iso from this folder.
#
# Run as root on an Ubuntu 24.04-or-newer x86-64 machine (a VM or WSL2 works),
# with internet access and about 6 GB of free disk space:
#
#     sudo ./build.sh
#
# The result is JellyfinOS.iso next to this script. Takes 15-30 minutes.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
WORK=${WORK:-$HERE/work}
OUT=${OUT:-$HERE/JellyfinOS.iso}
SUITE=resolute                         # Ubuntu 26.04 LTS
MIRROR=http://archive.ubuntu.com/ubuntu
C=$WORK/chroot
ISO=$WORK/iso

[ "$(id -u)" = 0 ] || { echo "Run as root: sudo $0"; exit 1; }

echo "==> Installing build tools"
apt-get update -q
DEBIAN_FRONTEND=noninteractive apt-get install -y -q debootstrap squashfs-tools xorriso \
    grub-pc-bin grub-efi-amd64-bin grub-common mtools dosfstools
[ -e /usr/share/debootstrap/scripts/$SUITE ] || ln -s gutsy /usr/share/debootstrap/scripts/$SUITE

unmount_all() { for m in dev/pts dev proc sys; do umount -l "$C/$m" 2>/dev/null || true; done; }
trap unmount_all EXIT

echo "==> Creating base Ubuntu system"
unmount_all
rm -rf "$WORK"
mkdir -p "$WORK"
debootstrap --arch=amd64 --variant=minbase --components=main,universe $SUITE "$C" $MIRROR

cat > "$C/etc/apt/sources.list" <<EOF
deb $MIRROR $SUITE main restricted universe
deb $MIRROR $SUITE-updates main restricted universe
deb http://security.ubuntu.com/ubuntu $SUITE-security main restricted universe
EOF
printf '#!/bin/sh\nexit 101\n' > "$C/usr/sbin/policy-rc.d"; chmod +x "$C/usr/sbin/policy-rc.d"
for m in proc sys dev dev/pts; do mount --bind /$m "$C/$m"; done
rm -f "$C/etc/resolv.conf"; cp -L /etc/resolv.conf "$C/etc/resolv.conf"

echo "==> Installing packages (kernel, kiosk, media, Bluetooth, installer tools)"
chroot "$C" /bin/bash -e <<'EOF'
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q --no-install-recommends \
  linux-image-generic linux-firmware initramfs-tools casper zstd \
  systemd-sysv systemd-resolved udev dbus dbus-user-session libpam-systemd sudo locales tzdata \
  network-manager ca-certificates curl iptables openssh-server rsync \
  cage libgl1-mesa-dri libegl-mesa0 libgles2 \
  python3 python3-gi gir1.2-gtk-3.0 gir1.2-webkit2-4.1 wlr-randr \
  gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly \
  gstreamer1.0-libav gstreamer1.0-gl gstreamer1.0-pipewire gstreamer1.0-alsa \
  pipewire pipewire-pulse wireplumber alsa-utils libspa-0.2-modules pulseaudio-utils \
  bluez libspa-0.2-bluetooth \
  fonts-noto-core fonts-dejavu-core whiptail cec-utils \
  grub-pc-bin grub-efi-amd64-bin grub2-common efibootmgr gdisk parted dosfstools e2fsprogs squashfs-tools \
  kbd console-setup-linux less nano
apt-get clean
EOF

echo "==> Adding Jellyfin OS files"
cp -a "$HERE/overlay/." "$C/"
# starts Jellyfin after auto-login (kept under a plain name in this folder)
install -D -m 644 "$HERE/files/skel-bash_profile" "$C/etc/skel/.bash_profile"
touch "$C/etc/skel/.hushlogin"        # no Ubuntu welcome text at start-up
chmod 755 "$C"/usr/local/bin/* "$C"/usr/local/sbin/*
chmod 440 "$C/etc/sudoers.d/jellyfin-os"

chroot "$C" /bin/bash -e <<'EOF'
useradd -m -s /bin/bash -c Jellyfin -G video,render,audio,input,bluetooth jellyfin
passwd -l jellyfin
ln -sf /usr/share/zoneinfo/Africa/Nairobi /etc/localtime; echo Africa/Nairobi > /etc/timezone
# A real language (the bare C locale crashes the Jellyfin web app)
sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
grep -q '^en_US.UTF-8' /etc/locale.gen || echo 'en_US.UTF-8 UTF-8' >> /etc/locale.gen
locale-gen
echo 'LANG=en_US.UTF-8' > /etc/default/locale
systemctl enable NetworkManager systemd-resolved bluetooth tailscaled
systemctl mask apt-daily.timer apt-daily-upgrade.timer motd-news.timer e2scrub_reap.service
# Remote access (SSH) is off until turned on in Settings; each box makes its own keys then
systemctl disable ssh.socket ssh.service
rm -f /etc/ssh/ssh_host_*
EOF

echo "==> Configuring the live (USB) boot"
sed -i 's/^export USERNAME=.*/export USERNAME="jellyfin"/;
        s/^export USERFULLNAME=.*/export USERFULLNAME="Jellyfin"/;
        s/^export HOST=.*/export HOST="jellyfin-os"/;
        s/^# export FLAVOUR=.*/export FLAVOUR="Jellyfin OS"/' "$C/etc/casper.conf"
# Casper steps meant for the Ubuntu desktop installer that Jellyfin OS doesn't need
( cd "$C/usr/share/initramfs-tools/scripts/casper-bottom" && rm -f \
    15autologin 25adduser 22desktop_settings 52gnome_initial_setup 44pk_allow_ubuntu \
    40install_driver_updates 57pollinate 58server_network 33enable_apport_crashes \
    61desktop_canary_tweaks 41apt_build_cache_cdrom 30accessibility 45jackd2 \
    34disable_kde_services 37disable_screensaver_lubuntu 59disable_mozc_autosetup )

echo "==> Keeping only network, Bluetooth and graphics firmware"
FW="$C/usr/lib/firmware"
mkdir "$FW.keep"
for f in rtl_nic rtl_bt i915 xe amdgpu radeon regulatory.db regulatory.db.p7s mediatek brcm cypress; do
    [ -e "$FW/$f" ] && mv "$FW/$f" "$FW.keep/"
done
mkdir -p "$FW.keep/intel" && mv "$FW"/intel/ibt-* "$FW.keep/intel/" 2>/dev/null || true
rm -rf "$FW" && mv "$FW.keep" "$FW"

echo 'COMPRESS=zstd' > "$C/etc/initramfs-tools/conf.d/compress"
chroot "$C" update-initramfs -u -k all

echo "==> Cleaning up"
rm -f "$C/usr/sbin/policy-rc.d" "$C/etc/resolv.conf"
ln -sf ../run/systemd/resolve/stub-resolv.conf "$C/etc/resolv.conf"
: > "$C/etc/machine-id"
rm -rf "$C"/var/lib/apt/lists/* "$C"/var/cache/apt/*.bin "$C"/tmp/*
find "$C/var/log" -type f -name '*.log' -delete
unmount_all

echo "==> Building the ISO"
KVER=$(basename "$(ls "$C"/boot/vmlinuz-* | sort -V | tail -1)" | sed 's/^vmlinuz-//')
mkdir -p "$ISO/casper" "$ISO/.disk" "$ISO/boot/grub"
cp "$C/boot/vmlinuz-$KVER" "$ISO/casper/vmlinuz"
cp "$C/boot/initrd.img-$KVER" "$ISO/casper/initrd"
chmod 644 "$ISO/casper/vmlinuz"
cp "$HERE/iso/boot/grub/grub.cfg" "$ISO/boot/grub/"
echo "Jellyfin OS $(cat "$HERE/overlay/etc/jellyfin-os/version") (Ubuntu 26.04 base) amd64" > "$ISO/.disk/info"
du -sb "$C" | cut -f1 > "$ISO/casper/filesystem.size"
# The installed system makes its own initrd, so leave the live one out
mksquashfs "$C" "$ISO/casper/filesystem.squashfs" -noappend -comp xz -Xbcj x86 -b 1M \
    -e "boot/initrd.img-$KVER" boot/initrd.img boot/initrd.img.old
grub-mkrescue -o "$OUT" "$ISO" -- -volid JELLYFIN_OS

echo
echo "Done: $OUT"
