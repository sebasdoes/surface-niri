# surface-niri: Fedora 45 + linux-surface kernel + Niri, bootc image.
# Kernel install block mirrors NexGen-3D-Printing/bazzite-sdx (GPLv3), which is
# proven against this exact kinoite toolchain.

ARG BASE_IMAGE=ghcr.io/ublue-os/kinoite-main:45
FROM scratch AS ctx
COPY system_files /

FROM ${BASE_IMAGE}
ARG BASE_IMAGE=ghcr.io/ublue-os/kinoite-main:45

### --- linux-surface kernel stack (pattern: bazzite-sdx) ---

## Import GPG key for Surface Linux repository
RUN mkdir -p /usr/share/keyrings && \
    curl -fsSL https://raw.githubusercontent.com/linux-surface/linux-surface/master/pkg/keys/surface.asc \
    | gpg --dearmor -o /usr/share/keyrings/linux-surface.gpg

## Add Surface Linux repository
RUN dnf config-manager addrepo --from-repofile=https://pkg.surfacelinux.com/fedora/linux-surface.repo

## Install Linux Surface kernel packages (replaces stock kernel)
RUN dnf5 install -y --allowerasing \
    kernel-surface \
    iptsd \
    libwacom-surface \
    libwacom-surface-data \
    surface-control \
    surface-dtx-daemon

## Remove stock kernel: bootc requires exactly one kernel in /usr/lib/modules
RUN dnf5 remove -y --setopt=protected_packages= \
    kernel kernel-core kernel-modules kernel-devel kernel-devel-matched && \
    for d in /usr/lib/modules/*/; do \
      if [[ ! "$d" =~ surface ]]; then rm -rf "$d"; fi; \
    done && \
    test "$(ls -1 /usr/lib/modules/ | wc -l)" -eq 1 && \
    rpm -q kernel-surface

## Ensure PLATFORM_ID for bootc tooling
RUN if ! grep -q '^PLATFORM_ID=' /usr/lib/os-release 2>/dev/null; then \
      . /usr/lib/os-release; \
      echo "PLATFORM_ID=\"platform:f${VERSION_ID:-45}\"" >> /usr/lib/os-release; \
    fi

### --- DankMaterialShell: one shell for both sessions ---

## DMS (official Fedora package) replaces waybar, fuzzel, mako/dunst, kanshi,
## cliphist, mate-polkit, hyprlock/hypridle/hyprpaper with a single shell
## providing bar, launcher, notifications, clipboard history, polkit agent,
## lock screen, idle and wallpaper handling — niri and Hyprland first-class.
## quickshell/matugen pull in as dependencies.
RUN dnf5 install -y DankMaterialShell \
  && test -x /usr/bin/dms

### --- Niri session stack (all official Fedora 45 packages) ---

RUN dnf5 install -y \
    niri \
    ly \
    foot \
    foot-terminfo \
    alacritty \
    brightnessctl \
    playerctl \
    pamixer \
    wl-clipboard \
    xwayland-satellite \
    gnome-keyring \
    xdg-user-dirs \
    zsh

### --- toolbox instead of distrobox ---

RUN dnf5 remove -y distrobox || true
RUN dnf5 install -y toolbox

### --- Greeter: ly via a real display-manager.service (shipped in system_files) ---

## ly 1.5 Fedora packaging ships only ly@.service templates; a custom
## display-manager.service (adapting the ly@ unit body to tty1 with plymouth
## handoff ordering) is copied in via system_files below. graphical.target
## finds it in /usr/lib, no /etc alias involved — rebase-proof.

### --- Hyprland session stack (kambiz/hyprland-stack COPR, fedora-45) ---

## solopasha (Hyprland's documented Fedora COPR) builds rawhide only and has
## no F45 chroot; kambiz/hyprland-stack tracks the full ecosystem on fc45/44/43
## (hyprland 0.57.x, aquamarine, lang/utils/cursor/graphics, lock/idle/paper,
## guiutils, protocols, uwsm). Complements the Niri session; ly offers both.
## Portals: xdg-desktop-portal-hyprland is not packaged for F45 — use the
## in-repo wlr portal (screencopy-based) + gtk fallback; grim/slurp for shots.
RUN dnf config-manager addrepo --from-repofile=https://copr.fedorainfracloud.org/coprs/kambiz/hyprland-stack/repo/fedora-45/kambiz-hyprland-stack-fedora-45.repo

## Lock/idle/wallpaper come from DankMaterialShell; no hyprlock/hypridle/paper.
RUN dnf5 install -y \
    hyprland \
    hyprland-guiutils \
    aquamarine \
    xdg-desktop-portal-wlr \
    grim \
    slurp \
  && test -f /usr/share/wayland-sessions/hyprland.desktop

### --- image files (copy last, wins over upstream) ---

COPY --from=ctx / /

### --- housekeeping ---

RUN rm -rf /var/cache/* /var/log/* /tmp/* 2>/dev/null || true
RUN test -f /usr/lib/systemd/system/display-manager.service && \
    test -f /usr/lib/systemd/system/ly@.service && \
    test -x /usr/bin/ly

## Metadata for the deployment info screen
RUN mkdir -p /etc/surface-niri && \
    SURFACE_KERNEL="$(rpm -q kernel-surface --qf '%{VERSION}-%{RELEASE}' 2>/dev/null || echo unknown)" && \
    . /usr/lib/os-release 2>/dev/null; \
    printf 'IMAGE=surface-niri\nFEDORA=%s\nSURFACE_KERNEL=%s\nBASE=%s\n' \
      "${VERSION_ID:-45}" "$SURFACE_KERNEL" "${BASE_IMAGE}" \
      > /etc/surface-niri/release-info

RUN /usr/bin/systemctl preset-all 2>/dev/null || true
