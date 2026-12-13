# surface-niri — Fedora Atomic (bootc) image for Surface devices with the Niri compositor

Fedora 45 base, linux-surface kernel, Niri as primary session, `ly` greeter,
`toolbox` instead of distrobox. Built to GitHub Container Registry by CI.

Design principles:

1. **Official Fedora 45 packages wherever they exist.** Niri, ly, foot,
   DankMaterialShell (bar/launcher/notifications/lock/idle/wallpaper for both
   sessions), xdg-desktop-portal-wlr, grim/slurp — all mainline F45.
   One deliberate exception: the Hyprland stack itself, from the
   kambiz/hyprland-stack COPR (Fedora doesn't package Hyprland; solopasha,
   Hyprland's documented COPR, builds rawhide only and has no F45 chroot).
2. **Plasma stays as a fallback session.** The base is Kinoite, so `ly` offers
   both `Niri` and `Plasma (Wayland)` sessions. If the compositor misbehaves,
   pick Plasma at the greeter and fix things. Costs disk, buys resilience.
3. **niri-zoom is an additive, independent layer** at `/usr/local/bin`
   (which is `/var/usrlocal` on Fedora Atomic: persistent, writable, untouched
   by rebase or image update). The image never contains it. Two binaries:
   `niri-zoomd` (daemon doing the zooming) + `niri-zoomctl` (control CLI).

## Rebase onto this image

From your current deployment (bazzite-sdx or any bazzite/Aurora/Bluefin):

```bash
sudo bootc switch ghcr.io/sebasdoes/surface-niri:latest
```

`:latest` is the slim image (Fedora CoreOS F45 base, Hyprland + niri + ly + DMS
2.x). It is the default channel and the only one with a weekly cron build.
The old bulky kinoite variant is deprecated: no schedule, no `latest`, manual
workflow dispatch only, tags `kinoite-legacy` / `kinoite-YYYYMMDD`.

Reboot. On first boot of the new deployment the stale display-manager alias in
`/etc` (persistent across rebases!) from the previous image shadows the image's
own `display-manager.service` unit — remove it once, from a TTY (Ctrl+Alt+F3):

```bash
sudo rm -f /etc/systemd/system/display-manager.service
sudo systemctl daemon-reload
sudo systemctl restart display-manager.service
```

The image ships its own `display-manager.service` (ly on tty1, plymouth-ordered),
found via /usr/lib — no alias needed after that one cleanup.

If the old user's config collides with the new session (as happened on the
bazzite GNOME→KDE rebase), test with a throwaway user before touching configs:

```bash
sudo useradd -m tester && sudo passwd tester
```

**Rollback any time:** `sudo bootc rollback` (previous deployment is kept).
If the rolled-back deployment hangs, same alias trick with its own DM
(gdm for bazzite-gnome-surface, plasmalogin for bazzite-sdx).

## niri-zoom (independent layer)

The built-in zoom PR (niri #3246) is not merged upstream yet. Until it is,
CI builds the `niri-zoom` tool (Ahmedhossamdev/niri-zoom — Ctrl+scroll,
1x–6x, follows cursor) and attaches both binaries to this repo's GitHub
releases (`zoom-latest`). Upstream evolved into a daemon + control CLI.

Install or update (two files, no privileges drama):

```bash
curl -fsSL -o /usr/local/bin/niri-zoomd \
  https://github.com/sebasdoes/surface-niri/releases/latest/download/niri-zoomd
curl -fsSL -o /usr/local/bin/niri-zoomctl \
  https://github.com/sebasdoes/surface-niri/releases/latest/download/niri-zoomctl
chmod +x /usr/local/bin/niri-zoomd /usr/local/bin/niri-zoomctl
```

Run it: start `niri-zoomd` (e.g. from your Niri startup config via
`spawn-at-startup "niri-zoomd"`), then use `niri-zoomctl` /
Ctrl+scroll per its README.

Remove entirely: `rm /usr/local/bin/niri-zoomd /usr/local/bin/niri-zoomctl`.
It never affects boot; if it breaks, the screen just doesn't magnify.
When Niri upstream merges zoom (track niri #1024), drop this tool and switch
to the built-in `zoom`/`set-zoom-level` bindings.

## Power / fan (Surface hardware)

```bash
surface-control fans set 40   # % fan duty
surface-control temp get      # temperatures
surface-control power-profile list
```

The image keeps `iptsd` (touch/pen), `libwacom-surface`, `surface-dtx-daemon`.

## Toolbox

`distrobox` was removed at image build time; `toolbox` is installed.

```bash
toolbox create
toolbox enter
```

## DankMaterialShell wiring

DMS (`/usr/bin/dms`, official Fedora package) is the shell for **both**
sessions. Start it once per session:

- **Niri** (`~/.config/niri/config.kdl`):
  replace `spawn-at-startup "waybar"` with
  `spawn-at-startup "dms" "run"`
  and point the launcher bind at the spotlight:
  `Mod+D { spawn "dms" "ipc" "call" "spotlight" "toggle"; }`
- **Hyprland** (`~/.config/hypr/hyprland.conf`):
  `exec-once = dms run`
  launcher: `bind = SUPER, D, exec, dms ipc call spotlight toggle`

Full CLI/IPC reference: <https://duxlabs.dev/docs/dms/keybinds-ipc>
Everything else (bar, notifications, lock screen, polkit, wallpaper, clipboard
history) is configured in DMS's built-in settings GUI.

## CI

Two workflows:

- `build-image` — weekly cron + on push: builds the container image, pushes
  `ghcr.io/sebasdoes/surface-niri:latest` + a dated tag.
- `build-niri-zoom` — weekly cron + manual: builds the zoom binary in a Rust
  container, refreshes the `zoom-latest` GitHub release.

Repo and image are public by design.
