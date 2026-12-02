# ROXos

A custom Linux desktop for gaming, web development and creative work. Built on [Bazzite](https://bazzite.gg) (Fedora Atomic + KDE Plasma) and tuned for an AMD GPU and a 4K OLED monitor.

- **Can't-break updates:** the OS is a read-only image rebuilt daily by GitHub Actions. Updates apply on reboot, and if one misbehaves, `roxos rollback` (or picking the older entry at boot) puts you back.
- **True-black OLED look:** ROXos color scheme, Inter + JetBrains Mono fonts, macOS-style window buttons, a slim top bar that gets out of the way of windows, and a centered dock that auto-hides so nothing sits still on the panel.
- **Gaming:** everything Bazzite ships (Steam, Proton, Gamescope, MangoHud, AMD tuning).
- **Dev:** VS Code, Node.js + npm, GitHub CLI, Podman + podman-compose, raised file-watcher limits for Vite/Next.
- **Audio:** PipeWire set up for low latency (DAWs can go down to 64 frames).
- **Wallpaper Engine:** the [Wallpaper Engine KDE plugin](https://github.com/catsout/wallpaper-engine-kde-plugin) is built in, so your Wallpaper Engine library plays as the desktop background.

## Wallpaper Engine setup

You need Wallpaper Engine on Steam (it's a Windows app, so Steam runs it through Proton).

1. In Steam, right-click **Wallpaper Engine** → Properties → Compatibility → turn on **Force the use of a specific Steam Play compatibility tool**, then install it. Subscribe to wallpapers in the Workshop as usual.
2. Right-click the desktop → **Configure Desktop and Wallpaper** → Wallpaper type: **Wallpaper Engine**.
3. Set the Steam library to `~/.local/share/Steam`, then pick a wallpaper.

Video and web wallpapers work well, and most scene wallpapers work. Some scene effects and scripted or audio-reactive features don't render exactly like on Windows. In the plugin settings, turn on pausing when a window is maximized or fullscreen so games and editing get the full GPU.

## Install (dual boot on its own drive)

Put ROXos on a **separate drive** from Windows so Windows updates can never touch it. Pick the drive from your motherboard's boot menu to switch.

### Option A: Bazzite installer, then switch (recommended)

1. From [bazzite.gg](https://bazzite.gg), download the **Desktop** edition for **AMD/Intel GPUs** with **KDE Plasma**.
2. Install it onto the new drive. If you're asked to enroll a Secure Boot key on first reboot, follow the prompt; that keeps Secure Boot on for Fortnite on Windows.
3. Open a terminal and switch to ROXos:
   ```bash
   sudo bootc switch ghcr.io/kennynova/roxos:latest
   ```
4. Reboot, then apply the look and install the extra apps:
   ```bash
   roxos theme
   roxos apps
   ```

### Option B: ROXos ISO

Run **Build ROXos installer ISO** from the repo's Actions tab, download the `ROXos-iso` artifact, and flash it to a USB stick with Fedora Media Writer or balenaEtcher.

## Everyday commands

| Command | What it does |
|---|---|
| `roxos theme` | Re-apply the ROXos look (resets panels) |
| `roxos apps` | Install the apps in `/usr/share/roxos/flatpaks.list` |
| `roxos update` | Download the newest ROXos (applies on reboot) |
| `roxos rollback` | Go back to the previous version on next reboot |
| `roxos status` | Show running and staged versions |
| `ujust` | Bazzite's own menu of setup tasks |

## Apps that need extra steps

- **DaVinci Resolve:** Bazzite has an installer for it in the `ujust` menu. The free Linux version can't decode H.264/H.265 or AAC, so either convert footage first or use Resolve Studio.
- **Ableton Live:** no Linux version. Try it in Bottles (installed by `roxos apps`), or keep using it on Windows. Bitwig Studio is the closest native alternative.
- **Fortnite:** its anti-cheat blocks Linux; play it on the Windows drive.

## Changing ROXos

| To change | Edit |
|---|---|
| Installed packages | `build_files/build.sh` |
| Colors | `system_files/usr/share/color-schemes/ROXos.colors` |
| Top bar and dock | `system_files/usr/share/plasma/look-and-feel/org.roxos.desktop/contents/layouts/` |
| Wallpaper | `system_files/usr/share/wallpapers/ROXos/` |
| Recommended apps | `system_files/usr/share/roxos/flatpaks.list` |

Push to `main` and the new image builds automatically; installed machines pick it up on their next update.
