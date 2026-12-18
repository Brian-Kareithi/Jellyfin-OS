<div align="center">

# Jellyfin OS

**A dedicated operating system that boots straight into [Jellyfin](https://jellyfin.org).**
Turn a PC into a TV-ready media box: no desktop, no login screen, no remote control required.

[![Latest release](https://img.shields.io/github/v/release/Brian-Kareithi/Jellyfin-OS?style=for-the-badge&logo=github&label=latest%20release)](https://github.com/Brian-Kareithi/Jellyfin-OS/releases/latest)
[![License](https://img.shields.io/github/license/Brian-Kareithi/Jellyfin-OS?style=for-the-badge)](LICENSE)
[![Base](https://img.shields.io/badge/base-Ubuntu%2026.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)](#good-to-know)
[![Architecture](https://img.shields.io/badge/arch-amd64-555?style=for-the-badge)](#good-to-know)

[Download](#download--install) · [Features](#features) · [What's new in 1.3](#whats-new-in-13) · [Build from source](#building-from-source) · [Project layout](#project-layout) · [User guide](USER-GUIDE.txt)

</div>

---

## What is Jellyfin OS?

Jellyfin OS is **Ubuntu 26.04 LTS with no desktop**. It logs in automatically on the first screen and runs one full-screen app — the same way SteamOS runs Steam:

```text
power on → GRUB → Linux → auto-login (user "jellyfin", tty1)
        → jellyfin-session → cage (single-app Wayland compositor)
        → jellyfin-screen (sets the resolution)
        → jellyfin-kiosk (GTK 3 + WebKit2 window showing your Jellyfin server)
```

If the computer has no working GPU driver (like the HP 268 Pro's Zhaoxin C-960 graphics), `jellyfin-session` switches everything to CPU (software) drawing. Measured on a scrolling Jellyfin-like page, the CPU work per scroll is: **GTK 4 at 1080p 10.8 s, GTK 3 at 1080p 9.0 s, GTK 3 at 720p 5.5 s**. That is why the window uses GTK 3 and the screen defaults to 720p without a GPU.

## What's new in 1.3

- **Update without reinstalling** — the USB boot menu has a new entry, *Update Jellyfin OS on this computer (keeps your settings)*. `jellyfin-install --update` finds the installed system (partition label `jellyfin-os`), shows the old and new version, and `rsync`s the new system over it while keeping `/home` (server, Jellyfin login, TV name, display settings), Tailscale, paired Bluetooth speakers, saved networks, SSH host keys, the admin password and remote-access state. It then rebuilds the initramfs and GRUB menu. The installer also warns if you pick *Install* on a machine that already has Jellyfin OS.
- **Ubuntu package updates** — *Settings → Updates → Update Ubuntu packages now* runs `apt update` + `full-upgrade` with progress on screen, and offers a restart when a new kernel needs one. Kernel updates refresh the GRUB menu automatically.
- **Screensaver** — after 2/5/10/15/30 minutes idle (default 10; or off), shows full-screen backdrops from your library: **Continue Watching** first, then **Next Up**, **Recently Added** and random items, with title or logo, episode number, description and a clock. It uses the login the Jellyfin web app already has, never starts while video or music is playing, and any key wakes it (without passing that key to Jellyfin).
- **Quick panel** — press **F12** or move the mouse to the right edge: a floating panel with rounded corners and a soft shadow appears on the right. It shows the clock and date, a status group (network type and address, Tailscale status and address, each with a colored dot), **volume** (output name, level, −/+ slider and *Mute*), four shortcut tiles (*Settings*, *Network*, *Bluetooth*, *Reload*) and *Restart* / *Shut down* (press twice; the button turns red and says *Press again*). It sizes itself to its contents (about 550 px tall), so everything fits on a 720p screen, and the remote's arrow keys move around it without falling back into the Jellyfin page. It's a native GTK overlay, so it works on every screen, including the loading screen, and it's hidden the rest of the time so it never covers Jellyfin or costs drawing work during playback. Keyboard/remote **volume keys** work any time and show a small floating volume bubble at the top of the screen. Volume is controlled through PipeWire (`wpctl`).
- **Redesigned settings menu** — grouped into *Jellyfin server*, *Display*, *Sound*, *Network*, *Updates* and *System*. The quick panel's Network and Bluetooth buttons jump straight to those pages (`jellyfin-setup --open`). The first-start server picker also offers *Connect Tailscale first* and *Other settings* before a server is chosen.
- **Terminal and admin password** — *System → Terminal* opens a shell. The first time, you create an admin password; then `sudo` works normally (e.g. `sudo apt update`). The settings helpers still work without the password.
- **Remote access (SSH)** — off by default. Turn it on under *Network*; it requires the admin password, and each box generates its own host keys (none are shipped in the image).
- **About page** — version, Ubuntu/kernel, addresses (LAN and Tailscale), CPU, memory, disk, graphics mode and resolution.
- **Mouse pointer auto-hide** — the pointer disappears after 3 seconds without movement.
- **Packages** — adds `openssh-server` and `rsync`; apt no longer installs "recommended" extras (`overlay/etc/apt/apt.conf.d/99-jellyfin-os`).

## What's new in 1.2

- **GTK 3 window** — `jellyfin-kiosk` moved from GTK 4 / WebKitGTK 6.0 to GTK 3 / WebKit2GTK 4.1. Without a GPU, GTK 4 spent more CPU time copying each finished frame to the screen than WebKit spent drawing it; GTK 3 does that copy much more cheaply (about 40% less CPU for this window in measurements). Nothing visible changed: saving your login, keyboard shortcuts (still caught before the Jellyfin page sees them), startup/shutdown, the loading screen, "Jellyfin OS" / TV name reporting, the `en-US` language fix and the blur/animation removal all work as before.
- **New `jellyfin-screen`** — sets the display resolution before Jellyfin opens. It reads your setting (`720p`, `900p`, `1080p` or `native`), asks the screen which modes it supports, and switches while keeping the current refresh rate (usually 60 Hz). If the screen doesn't offer that mode, it leaves the display alone instead of risking a black screen. With no setting, it picks 720p without a GPU and the screen's own resolution with one.
- **New Screen resolution menu item** — `Ctrl+Alt+S` → *Screen resolution* lists the four options with a short explanation of the trade-off. The choice is saved and applies the next time the Jellyfin screen opens — for example when you choose *Back to Jellyfin*.
- **Package changes** — `build.sh` drops `gir1.2-gtk-4.0` and `gir1.2-webkit-6.0`, and adds `gir1.2-gtk-3.0`, `gir1.2-webkit2-4.1` and `wlr-randr` (the tool `jellyfin-screen` uses to change the resolution).
- **Docs** — the README and user guide are updated for 1.2, including the measurements above.

## Features

- **Appliance-style boot** — power on and Jellyfin opens; no desktop, no login prompt, no pop-ups.
- **Smart loading screen** — waits for network → Tailscale → your Jellyfin server, then opens the app the moment the server answers. If the server goes away, it goes back to waiting.
- **Native client identity** — reports itself to Jellyfin as **Jellyfin OS** with your own TV name (e.g. "Living Room TV") instead of "Safari", and forces the `en-US` locale so the web app behaves.
- **Server auto-discovery** — finds Jellyfin servers on your LAN using Jellyfin's UDP discovery protocol (port 7359); or type an address by hand.
- **Screen resolution control** — defaults to 720p on machines without a GPU (less than half the pixels of 1080p, smoother scrolling), native on machines with one. Pick 720p, 900p, 1080p or native in the settings menu; if the screen doesn't support a mode, it is left untouched.
- **Quick panel** (`F12` or the right screen edge) — clock, network and Tailscale status, volume slider and mute, and shortcuts to settings, Bluetooth, reload, restart and shut down. Volume keys work too.
- **Settings menu** (`Ctrl+Alt+S`) — server, display (resolution, screensaver, TV name), sound and Bluetooth, network (Tailscale, remote access), updates, and system (terminal, admin password, about, error log, restart, shut down).
- **Screensaver** — your Continue Watching and Next Up shows, then recently added and the rest of the library, with a clock; never interrupts playback.
- **Updates without reinstalling** — update from a new ISO while keeping all settings, and update Ubuntu packages from the settings menu.
- **Terminal, admin password and optional SSH** — full `sudo` once you set a password; remote access off by default.
- **Bluetooth speakers** — pair, connect, forget, and switch output back to HDMI. Paired speakers reconnect automatically on every boot.
- **Tailscale VPN** — downloaded on first use, logs in with a QR code, then connects by itself on every start.
- **Internal-disk installer** — copies the live system to the SSD with a GPT layout that boots on both **BIOS and UEFI** machines, and keeps the server, Bluetooth and Tailscale setup you made from the USB stick.
- **Software-rendering fallback** — lightweight GTK 3 window, CPU painting with multiple threads, and animations/blur disabled when there is no GPU driver, so even uncertified hardware stays usable.
- **Keyboard-first controls** — `F12` quick panel, `Ctrl+Alt+S` settings, `F5` reload, `Alt+←` back, `Ctrl+Alt+P` power off, `Ctrl+Alt+R` restart, volume keys. The mouse pointer hides itself when not in use.

## Download & install

Grab the ready-made image from the [**latest release**](https://github.com/Brian-Kareithi/Jellyfin-OS/releases/latest):

| File | What it is |
|---|---|
| `JellyfinOS.iso` | Bootable hybrid ISO (BIOS + UEFI) for Jellyfin OS 1.3, about 680 MB |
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
| **Update Jellyfin OS on this computer (keeps your settings)** | For a new version when Jellyfin OS is already installed — replaces the system, keeps server, login, TV name, display settings, Tailscale, Bluetooth, admin password and remote access |
| **Install Jellyfin OS to this computer's disk (erases it)** | First-time install onto the internal disk — **erases the entire disk** (Windows and files); asks twice before doing anything |
| **Jellyfin OS (safe graphics)** | Forces software rendering — use this if the screen stays black |

When the installer finishes, press Enter. When the screen goes black, remove the USB stick — the PC now boots straight into Jellyfin.

> For the full walkthrough (including first-time server setup and Bluetooth pairing) see [`USER-GUIDE.txt`](USER-GUIDE.txt).

## Using Jellyfin OS

### First start

1. The setup screen searches your network for Jellyfin servers. Pick yours, or choose **Type a server address** (e.g. `192.168.1.20:8096`, or your server's Tailscale name / `100.x` address). Only a hostname or IP is needed — port `8096` is added automatically. If your server is only reachable over Tailscale, choose **Connect Tailscale first**; **Other settings** opens the menu before a server is chosen.
2. Log in to Jellyfin as usual. The session is remembered in a persistent cookie store.
3. From then on, every boot shows the loading screen (`network → Tailscale → Jellyfin server`) and opens Jellyfin by itself.

### Keyboard shortcuts

| Shortcut | Action |
|---|---|
| `F12` (or mouse to the right edge) | Open / close the quick panel |
| `Ctrl+Alt+S` | Open the settings menu |
| Volume up / down / mute keys | Change the volume (shows a small volume bubble) |
| `Ctrl+Alt+P` | Power off |
| `Ctrl+Alt+R` | Restart |
| `F5` | Reload Jellyfin |
| `Alt+←` (or Back) | Go back in Jellyfin |

### Quick panel (`F12` or the right screen edge)

A floating, rounded panel on the right: clock and date · network and Tailscale status · volume (output, level, −/+ slider, *Mute*) · tiles for *Settings*, *Network*, *Bluetooth* and *Reload* · *Restart* / *Shut down* (press twice to confirm). Arrow keys and Tab move between the controls and wrap around inside the panel; Left/Right change the volume when the slider is selected. Closes when the mouse leaves it, on `Esc`/`F12`, or when you click into Jellyfin.

### Settings menu (`Ctrl+Alt+S`)

| Section | What's in it |
|---|---|
| **Jellyfin server** | Pick a discovered server or type an address |
| **Display** | *Screen resolution* (720p default without a GPU, 900p, 1080p, native) · *Screensaver* (2/5/10/15/30 min or off; default 10) · *TV name* (what casting and the server's device list show, instead of "Safari") |
| **Sound** | Bluetooth speakers: pair, connect, forget, or switch back to TV / HDMI. Paired speakers reconnect on their own. No built-in Bluetooth? Plug in a USB adapter. |
| **Network** | This box's address · *Tailscale VPN* (downloaded from `pkgs.tailscale.com` on first use, QR-code login) · *Remote access (SSH)* |
| **Updates** | *Update Ubuntu packages now* (`apt update` + `full-upgrade`) · how to update Jellyfin OS itself from a new ISO |
| **System** | *Terminal* · *Admin password* · *About this box* · *Error log* · *Restart* · *Shut down* |

When running from the USB stick, the menu also offers *Install* and *Update the Jellyfin OS on this computer*.

### Terminal, admin password and remote access

- *System → Terminal* opens a shell; type `exit` to return. The first time, you are asked to create an **admin password** for the `jellyfin` user; after that `sudo` works as usual, e.g. `sudo apt update && sudo apt upgrade`. Change it later under *System → Admin password* (uses `passwd`).
- *Network → Remote access (SSH)* turns SSH on or off (off by default; requires the admin password). Then `ssh jellyfin@<address>` from another computer, also over Tailscale.

### Updating

- **Ubuntu packages:** *Settings → Updates → Update Ubuntu packages now*.
- **Jellyfin OS itself:** flash the new ISO, boot the PC from the USB stick, and pick **Update Jellyfin OS on this computer (keeps your settings)**. Packages you installed yourself with `apt` are replaced by the new version's; reinstall them afterwards.

## Performance on machines without a GPU

The HP 268 Pro's built-in Zhaoxin graphics have no Linux driver, so the processor draws the whole screen and decodes all video. Jellyfin OS already:

- **runs the screen at 720p by default** (less than half the pixels of 1080p; your TV scales it up) — change it in `Ctrl+Alt+S` → *Screen resolution*,
- **uses GTK 3**, which copies finished frames to the screen much more cheaply than GTK 4,
- **turns off blur effects and animations** (`FAST_CSS`) and draws web pages with up to 4 CPU cores.

Measured on a scrolling Jellyfin-like page, the CPU work per scroll is:

| Setup | CPU work per scroll |
|---|---|
| GTK 4, 1080p | 10.8 s |
| GTK 3, 1080p | 9.0 s |
| GTK 3, 720p | 5.5 s |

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

1. `debootstrap`s a minimal Ubuntu 26.04 LTS (`resolute`) amd64 system and installs the kernel, firmware, NetworkManager, Bluetooth/audio stack, OpenSSH server, `rsync`, `cage`, Python 3 + GTK 3 + WebKit2GTK 4.1, `wlr-randr`, GStreamer plugins, `whiptail` and installer tools.
2. Copies the [`overlay/`](overlay) tree into the root filesystem, installs [`files/skel-bash_profile`](files/skel-bash_profile) as `/etc/skel/.bash_profile`, and fixes permissions.
3. Creates the `jellyfin` user (no password until you set one; groups `video`, `render`, `audio`, `input`, `bluetooth`), sets the `en_US.UTF-8` locale and `Africa/Nairobi` time zone, enables `NetworkManager`, `systemd-resolved`, `bluetooth` and `tailscaled`, and leaves SSH disabled with no host keys.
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
| Default resolution without a GPU | the `pref=720p` default in `overlay/usr/local/bin/jellyfin-screen` |
| Screensaver look and content | `SCREENSAVER_JS` in `overlay/usr/local/bin/jellyfin-kiosk` |
| Quick panel look and contents | `PANEL_CSS` and the `QuickPanel` class in `overlay/usr/local/bin/jellyfin-kiosk` |
| Default screensaver delay | `screensaver_minutes()` in `overlay/usr/local/bin/jellyfin-kiosk` (and `saver_now()` in `jellyfin-setup`) |
| What an update keeps | the `/tmp/jfos-keep` list in `overlay/usr/local/sbin/jellyfin-install` |
| Version number | `overlay/etc/jellyfin-os/version` (and `APP_VERSION` in `jellyfin-kiosk`) |
| Resolution choices and explanations | `set_resolution()` in `overlay/usr/local/bin/jellyfin-setup` |
| Extra software | the `apt-get install` list in `build.sh` |
| Time zone | the `Africa/Nairobi` lines in `build.sh` |
| Version reported to Jellyfin | `APP_VERSION` in `overlay/usr/local/bin/jellyfin-kiosk` |

## Project layout

| Path | What it does |
|---|---|
| `build.sh` | Builds the ISO from scratch (run as root on Ubuntu 24.04+) |
| `iso/boot/grub/grub.cfg` | USB boot menu: run, update, install, safe graphics |
| `overlay/` | Files copied into the OS as they are |
| `overlay/usr/local/bin/jellyfin-session` | Main loop: setup if needed, run `jellyfin-screen`, start cage + Jellyfin, handle install/update boot entries and quick-panel page shortcuts, power keys, reconnect Bluetooth speakers, software-rendering fallback |
| `overlay/usr/local/bin/jellyfin-screen` | Sets the screen resolution before Jellyfin opens (`720p` by default without a GPU; `720p`, `900p`, `1080p` or `native`); keeps the refresh rate and leaves the screen alone if a mode isn't supported |
| `overlay/usr/local/bin/jellyfin-kiosk` | The full-screen Jellyfin window (Python, GTK 3, WebKit2GTK 4.1): quick panel (`QuickPanel`: clock, network, volume via `wpctl`, shortcuts), volume keys, screensaver and mouse-pointer auto-hide (`SCREENSAVER_JS`), loading screen that waits for network/Tailscale/server, reports itself to Jellyfin as "Jellyfin OS" with your TV name (instead of "Safari"), en-US language, CPU-saving styles, keyboard shortcuts |
| `overlay/usr/local/bin/jellyfin-setup` | Settings menu (`Ctrl+Alt+S`): server, display, sound, network, updates, system; first-start server picker; install/update when live; `--open <page>` for the quick panel's shortcuts |
| `overlay/usr/local/bin/jellyfin-discover` | Finds Jellyfin servers on the network (UDP port 7359) |
| `overlay/usr/local/bin/jellyfin-bluetooth` | Pair, connect and forget Bluetooth speakers; switch sound output |
| `overlay/usr/local/sbin/jellyfin-tailscale` | Downloads Tailscale from `tailscale.com` the first time, then logs in with a QR code |
| `overlay/usr/local/sbin/jellyfin-install` | Install: copies the OS from the USB stick to an internal disk (GPT, BIOS + UEFI boot). `--update`: replaces an installed system with the USB version via `rsync`, keeping `/home`, Tailscale, Bluetooth, saved networks, SSH host keys, passwords and Jellyfin OS settings |
| `overlay/usr/local/sbin/jellyfin-update-packages` | *Settings → Updates*: `apt update` + `full-upgrade` |
| `overlay/usr/local/sbin/jellyfin-password` | Creates the admin password the first time (later changes use `passwd`) |
| `overlay/usr/local/sbin/jellyfin-ssh` | Turns remote access (SSH) on or off |
| `overlay/etc/jellyfin-os/version` | The Jellyfin OS version number |
| `overlay/etc/apt/apt.conf.d/99-jellyfin-os` | apt installs no "recommended" extras, keeping the system small |
| `overlay/etc/systemd/system/getty@tty1.service.d/autologin.conf` | Auto-login on the first screen |
| `overlay/etc/systemd/system/tailscaled.service` | Runs Tailscale at boot once it has been downloaded |
| `overlay/etc/sudoers.d/jellyfin-os` | Full `sudo` with the admin password; the settings menu's helpers work without one |
| `overlay/etc/sysctl.d/60-jellyfin-os-webkit.conf` | Allows WebKit's security sandbox to work |
| `overlay/etc/NetworkManager/conf.d/10-jellyfin-os.conf` | Lets NetworkManager handle wired networking |
| `overlay/etc/default/grub` | Quiet, fast boot menu on the installed system |
| `overlay/etc/hostname`, `overlay/etc/hosts` | Sets the machine's hostname to `jellyfin-os` |
| `files/skel-bash_profile` | Installed as the `jellyfin` user's `.bash_profile`: starts `jellyfin-session` after auto-login |
| `USER-GUIDE.txt` | Step-by-step guide to flashing the USB stick, installing and using Jellyfin OS |

## Good to know

- **Updating to a new version:** flash the new ISO and choose **Update Jellyfin OS on this computer** — your settings are kept (see [Updating](#updating)). While running live from the USB stick nothing is kept after power-off; set up Tailscale and Bluetooth **after** installing to the SSD.
- **Wi-Fi is left out on purpose** (wired only). To add it back, keep `iwlwifi-*`, `rtw88`, `rtw89` and `rtlwifi` in the firmware step of `build.sh` and add a Wi-Fi item (`nmtui-connect`) to `jellyfin-setup`.
- **Tailscale isn't in Ubuntu's archive**, so it isn't built into the image. It downloads from `pkgs.tailscale.com` the first time you open *Tailscale VPN*.
- **Secure Boot:** the ISO's boot loader isn't signed — turn Secure Boot off in the BIOS.
- **Remote access:** SSH is off by default. Turn it on in *Network → Remote access* after setting an admin password; the image ships no SSH host keys, so each box makes its own.
- **Single user:** the only account is `jellyfin`. It has no password until you create the admin password in *System*; until then `sudo` is limited to the settings menu's helpers.
- **Architecture:** `amd64` (x86-64) only.
- **Version:** Jellyfin OS 1.3 is based on Ubuntu 26.04 LTS.

## Contributing

Issues and pull requests are welcome! If you are reporting a problem, please include:

- your hardware (CPU, GPU, Bluetooth adapter),
- whether you ran live from USB or installed to disk,
- any relevant lines from **Settings → Error log** (`Ctrl+Alt+S`), copied from `~/.local/state/jellyfin-os/kiosk.log`.

## License

Released under the [MIT License](LICENSE).

## Credits

Built on the shoulders of [Jellyfin](https://jellyfin.org), [Ubuntu](https://ubuntu.com) and Casper, [cage](https://github.com/cage-kiosk/cage), [GTK](https://www.gtk.org) / [WebKitGTK](https://webkitgtk.org), [wlr-randr](https://github.com/emersion/wlr-randr), [Tailscale](https://tailscale.com), [BlueZ](http://www.bluez.org), and [PipeWire](https://pipewire.org).
