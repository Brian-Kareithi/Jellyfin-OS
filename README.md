<div align="center">

# Jellyfin OS

**A dedicated operating system that boots straight into [Jellyfin](https://jellyfin.org).**
Turn a PC into a TV-ready media box: no desktop, no login screen, no remote control required.

[![Latest release](https://img.shields.io/github/v/release/Brian-Kareithi/Jellyfin-OS?style=for-the-badge&logo=github&label=latest%20release)](https://github.com/Brian-Kareithi/Jellyfin-OS/releases/latest)
[![License](https://img.shields.io/github/license/Brian-Kareithi/Jellyfin-OS?style=for-the-badge)](LICENSE)
[![Base](https://img.shields.io/badge/base-Ubuntu%2026.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)](#good-to-know)
[![Architecture](https://img.shields.io/badge/arch-amd64-555?style=for-the-badge)](#good-to-know)

[Download](#download--install) · [Features](#features) · [Build from source](#building-from-source) · [Project layout](#project-layout) · [User guide](USER-GUIDE.txt)

</div>

---

## What is Jellyfin OS?

Jellyfin OS is **Ubuntu 26.04 LTS with no desktop**. It logs in automatically on the first screen and runs one full-screen app — the same way SteamOS runs Steam:

```text
power on → GRUB → Linux → auto-login (user "jellyfin", tty1)
        → jellyfin-session → cage (single-app Wayland compositor)
        → jellyfin-kiosk (GTK4 + WebKitGTK window showing your Jellyfin server)
```

If the computer has no working GPU driver (like the HP 268 Pro's Zhaoxin C-960 graphics), `jellyfin-session` automatically switches everything to CPU (software) drawing and the kiosk applies lightweight styles, so the same image works on machines with or without GPU acceleration.

## Features

- **Appliance-style boot** — power on and Jellyfin opens; no desktop, no login prompt, no pop-ups.
- **Smart loading screen** — waits for network → Tailscale → your Jellyfin server, then opens the app the moment the server answers. If the server goes away, it goes back to waiting.
- **Native client identity** — reports itself to Jellyfin as **Jellyfin OS** with your own TV name (e.g. "Living Room TV") instead of "Safari", and forces the `en-US` locale so the web app behaves.
- **Server auto-discovery** — finds Jellyfin servers on your LAN using Jellyfin's UDP discovery protocol (port 7359); or type an address by hand.
- **Settings menu** (`Ctrl+Alt+S`) — change server, name the TV, manage Bluetooth speakers, set up Tailscale, read the error log, install to disk, or shut down.
- **Bluetooth speakers** — pair, connect, forget, and switch output back to HDMI. Paired speakers reconnect automatically on every boot.
- **Tailscale VPN** — downloaded on first use, logs in with a QR code, then connects by itself on every start.
- **Internal-disk installer** — copies the live system to the SSD with a GPT layout that boots on both **BIOS and UEFI** machines, and keeps the server, Bluetooth and Tailscale setup you made from the USB stick.
- **Software-rendering fallback** — CPU drawing with multiple painting threads and animations/blur disabled when there is no GPU driver, so even uncertified hardware stays usable.
- **Keyboard-first controls** — `F5` reload, `Alt+←` back, `Ctrl+Alt+S` settings, `Ctrl+Alt+P` power off, `Ctrl+Alt+R` restart.

## Download & install

Grab the ready-made image from the [**latest release**](https://github.com/Brian-Kareithi/Jellyfin-OS/releases/latest):

| File | What it is |
|---|---|
| `JellyfinOS.iso` | Bootable hybrid ISO (BIOS + UEFI), about 680 MB |
| `JellyfinOS.iso.sha256` | SHA-256 checksum for verifying the download |

### 1. Flash a USB stick (4 GB or more — it will be erased)

Use [balenaEtcher](https://etcher.balena.io) or [Rufus](https://rufus.ie):

- **balenaEtcher:** *Flash from file* → pick `JellyfinOS.iso` → pick the USB stick → *Flash*.
- **Rufus:** pick the USB stick → *SELECT* → `JellyfinOS.iso` → *START*. If asked, choose **DD image mode**.

Verify the download first if you like:

```bash
sha256sum -c JellyfinOS.iso.sha256      # Linux
```

```powershell
Get-FileHash .\JellyfinOS.iso -Algorithm SHA256   # Windows PowerShell (compare with the .sha256 file)
```

### 2. Boot the target PC from the USB stick

- Plug the USB stick in, power on, and tap the boot-menu key straight away (usually **F9**, **F12** or **Esc**; on HP machines it is F9).
- If the machine refuses to boot from USB, open the BIOS setup (**F10** or **Del**), turn **Secure Boot off**, and try again.

### 3. Run it or install it

A GRUB menu appears for 5 seconds:

| Menu entry | What it does |
|---|---|
| **Jellyfin OS** | Runs live from the USB stick — try it out; nothing is saved when you power off |
| **Install Jellyfin OS to this computer's disk** | Copies the OS onto the internal disk — **erases the entire disk** (Windows and files); asks twice before doing anything |
| **Jellyfin OS (safe graphics)** | Forces software rendering — use this if the screen stays black |

When the installer finishes, press Enter. When the screen goes black, remove the USB stick — the PC now boots straight into Jellyfin.

> For the full walkthrough (including first-time server setup and Bluetooth pairing) see [`USER-GUIDE.txt`](USER-GUIDE.txt).

## Using Jellyfin OS

### First start

1. The setup screen searches your network for Jellyfin servers. Pick yours, or choose **Type a server address** (e.g. `192.168.1.20:8096`, or your server's Tailscale name / `100.x` address). Only a hostname or IP is needed — port `8096` is added automatically.
2. Log in to Jellyfin as usual. The session is remembered in a persistent cookie store.
3. From then on, every boot shows the loading screen (`network → Tailscale → Jellyfin server`) and opens Jellyfin by itself.

### Keyboard shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl+Alt+S` | Open the settings menu |
| `Ctrl+Alt+P` | Power off |
| `Ctrl+Alt+R` | Restart |
| `F5` | Reload Jellyfin |
| `Alt+←` (or Back) | Go back in Jellyfin |

### Settings menu (`Ctrl+Alt+S`)

- **Change Jellyfin server** — pick another discovered server or type an address.
- **TV name** — the name your phone shows when casting and in your server's device list (instead of "Safari"). Up to 40 characters.
- **Bluetooth speakers** — pair a new speaker (put it in pairing mode, then pick it from the list), connect/forget paired speakers, or switch playback back to the TV / HDMI output. Paired speakers reconnect on their own whenever they are switched on. Many desktop PCs have no built-in Bluetooth — plug in a USB Bluetooth adapter if the menu reports none.
- **Tailscale VPN** — the first time, it downloads Tailscale from `pkgs.tailscale.com`, then shows a QR code to scan with your phone. After that it connects automatically at every boot.
- **Error log** — the latest Jellyfin screen / WebKit errors, for bug hunting.
- **Install Jellyfin OS to this computer's disk** — shown when running from the USB stick.
- **Shut down**

## Performance on machines without a GPU

Jellyfin OS already does the heavy lifting in software mode:

- draws web pages with up to 4 CPU painting threads (`WEBKIT_SKIA_CPU_PAINTING_THREADS`),
- disables blur effects, transitions and animations in the Jellyfin web app (`FAST_CSS`),
- disables WebGL and hardware acceleration inside WebKit.

You can help further **from Jellyfin's own settings on the TV**:

- *Profile picture → Settings → Display*: turn **off** *Backdrops*, *Theme songs* and *Theme videos*.
- *Settings → Playback*: set *Maximum allowed streaming quality* to 1080p (or 720p) so your server converts 4K/HEVC files first.

The real fix is a cheap GPU (AMD RX 550/560 or Intel Arc A310). Jellyfin OS picks it up automatically — nothing to configure.

## Building from source

### Requirements

- Root on an **Ubuntu 24.04-or-newer x86-64** machine (a VM or WSL2 works)
- Internet access
- About **6 GB of free disk space**
- 15–30 minutes

`build.sh` installs its own build tools (`debootstrap`, `squashfs-tools`, `xorriso`, GRUB, `mtools`, `dosfstools`).

### Build

```bash
git clone https://github.com/Brian-Kareithi/Jellyfin-OS.git
cd Jellyfin-OS
sudo ./build.sh
```

The result is `JellyfinOS.iso` next to the script. You can override the scratch directory and output path:

```bash
sudo WORK=/mnt/fast/work OUT=/mnt/fast/JellyfinOS.iso ./build.sh
```

### What the build does

1. `debootstrap`s a minimal Ubuntu 26.04 LTS (`resolute`) amd64 system and installs the kernel, firmware, NetworkManager, Bluetooth/audio stack, `cage`, Python 3 + GTK4 + WebKitGTK 6.0, GStreamer plugins, `whiptail` and installer tools.
2. Copies the [`overlay/`](overlay) tree into the root filesystem, installs [`files/skel-bash_profile`](files/skel-bash_profile) as `/etc/skel/.bash_profile`, and fixes permissions.
3. Creates the passwordless `jellyfin` user (groups `video`, `render`, `audio`, `input`, `bluetooth`), sets the `en_US.UTF-8` locale and `Africa/Nairobi` time zone, and enables `NetworkManager`, `systemd-resolved`, `bluetooth` and `tailscaled`.
4. Configures the live boot via Casper (removing the Ubuntu desktop-only scripts it does not need), keeps only network/Bluetooth/graphics firmware, and rebuilds the initramfs with zstd.
5. Packs the filesystem into an xz-compressed squashfs (multi-threaded, BCJ x86 filter) and builds a hybrid BIOS/UEFI ISO with `grub-mkrescue` (volume label `JELLYFIN_OS`).

## Customizing

Edit the files in `overlay/` (or the variables at the top of `build.sh`), then run `sudo ./build.sh` again. Some starting points:

| Want to change… | Where |
|---|---|
| Colours of the setup screens | `NEWT_COLORS` at the top of `overlay/usr/local/bin/jellyfin-setup` |
| Keyboard shortcuts | `on_key()` in `overlay/usr/local/bin/jellyfin-kiosk` |
| Loading screen look | `LOADING_PAGE` in `overlay/usr/local/bin/jellyfin-kiosk` |
| Speed-up styles without a GPU | `FAST_CSS` in `overlay/usr/local/bin/jellyfin-kiosk` |
| Extra software | the `apt-get install` list in `build.sh` |
| Time zone | the `Africa/Nairobi` lines in `build.sh` |
| Version reported to Jellyfin | `APP_VERSION` in `overlay/usr/local/bin/jellyfin-kiosk` |

## Project layout

| Path | What it does |
|---|---|
| `build.sh` | Builds the ISO from scratch (run as root on Ubuntu 24.04+) |
| `iso/boot/grub/grub.cfg` | USB boot menu: run, install, safe graphics |
| `overlay/` | Files copied into the OS as they are |
| `overlay/usr/local/bin/jellyfin-session` | Main loop: setup if needed, start cage + Jellyfin, handle power keys, reconnect Bluetooth speakers, software-rendering fallback |
| `overlay/usr/local/bin/jellyfin-kiosk` | The full-screen Jellyfin window (Python, GTK4, WebKitGTK): loading screen, client identity, en-US language, CPU-saving styles, keyboard shortcuts |
| `overlay/usr/local/bin/jellyfin-setup` | Settings menu (`Ctrl+Alt+S`): server, TV name, Bluetooth, Tailscale, error log, install, shut down |
| `overlay/usr/local/bin/jellyfin-discover` | Finds Jellyfin servers on the network (UDP port 7359) |
| `overlay/usr/local/bin/jellyfin-bluetooth` | Pair, connect and forget Bluetooth speakers; switch sound output |
| `overlay/usr/local/sbin/jellyfin-tailscale` | Downloads Tailscale from `tailscale.com` the first time, then logs in with a QR code |
| `overlay/usr/local/sbin/jellyfin-install` | Copies the OS from the USB stick to an internal disk (GPT, BIOS + UEFI boot) |
| `overlay/etc/systemd/system/getty@tty1.service.d/autologin.conf` | Auto-login on the first screen |
| `overlay/etc/systemd/system/tailscaled.service` | Runs Tailscale at boot once it has been downloaded |
| `overlay/etc/sudoers.d/jellyfin-os` | Lets the `jellyfin` user run only the installer, Tailscale, Bluetooth and power commands as root |
| `overlay/etc/sysctl.d/60-jellyfin-os-webkit.conf` | Allows WebKit's security sandbox to work |
| `overlay/etc/NetworkManager/conf.d/10-jellyfin-os.conf` | Lets NetworkManager handle wired networking |
| `overlay/etc/default/grub` | Quiet, fast boot menu on the installed system |
| `overlay/etc/hostname`, `overlay/etc/hosts` | Sets the machine's hostname to `jellyfin-os` |
| `files/skel-bash_profile` | Installed as the `jellyfin` user's `.bash_profile`: starts `jellyfin-session` after auto-login |
| `USER-GUIDE.txt` | Step-by-step guide to flashing the USB stick, installing and using Jellyfin OS |

## Good to know

- **Updating to a new version:** flash the new ISO to the USB stick and install again — this **erases the SSD**, so afterwards pick the server, log in to Jellyfin, pair speakers and connect Tailscale again. While running live from the USB stick nothing is kept after power-off; set up Tailscale and Bluetooth **after** installing to the SSD.
- **Wi-Fi is left out on purpose** (wired only). To add it back, keep `iwlwifi-*`, `rtw88`, `rtw89` and `rtlwifi` in the firmware step of `build.sh` and add a Wi-Fi item (`nmtui-connect`) to `jellyfin-setup`.
- **Tailscale isn't in Ubuntu's archive**, so it isn't built into the image. It downloads from `pkgs.tailscale.com` the first time you open *Tailscale VPN*.
- **Secure Boot:** the ISO's boot loader isn't signed — turn Secure Boot off in the BIOS.
- **Single user:** the only account is `jellyfin` (no password, `sudo` limited to installer, Tailscale, Bluetooth and power commands).
- **Architecture:** `amd64` (x86-64) only.
- **Version:** Jellyfin OS 1.1 is based on Ubuntu 26.04 LTS.

## Contributing

Issues and pull requests are welcome! If you are reporting a problem, please include:

- your hardware (CPU, GPU, Bluetooth adapter),
- whether you ran live from USB or installed to disk,
- any relevant lines from **Settings → Error log** (`Ctrl+Alt+S`), copied from `~/.local/state/jellyfin-os/kiosk.log`.

## License

Released under the [MIT License](LICENSE).

## Credits

Built on the shoulders of [Jellyfin](https://jellyfin.org), [Ubuntu](https://ubuntu.com) and Casper, [cage](https://github.com/cage-kiosk/cage), [GTK](https://www.gtk.org) / [WebKitGTK](https://webkitgtk.org), [Tailscale](https://tailscale.com), [BlueZ](http://www.bluez.org), and [PipeWire](https://pipewire.org).
