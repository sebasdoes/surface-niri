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

### --- Niri session stack (all official Fedora 45 packages) ---

RUN dnf5 install -y \
    niri \
    ly \
    waybar \
    fuzzel \
    foot \
    foot-terminfo \
    alacritty \
    mako \
    dunst \
    kanshi \
    brightnessctl \
    playerctl \
    pamixer \
    wl-clipboard \
    cliphist \
    xwayland-satellite \
    mate-polkit \
    gnome-keyring \
    xdg-user-dirs

### --- toolbox instead of distrobox ---

RUN dnf5 remove -y distrobox || true
RUN dnf5 install -y toolbox

### --- Greeter: ly (TUI, getty-style template unit) on tty2 ---

## ly 1.5 on Fedora ships ly@.service (no plain ly.service, no display-manager
## alias). Enablement lives in /usr (inside the bootc image), so it survives
## rebases — unlike /etc symlinks.
RUN test -f /usr/lib/systemd/system/ly@.service && \
    mkdir -p /usr/lib/systemd/system/multi-user.target.wants && \
    ln -sf ../ly@.service /usr/lib/systemd/system/multi-user.target.wants/ly@tty2.service

### --- image files (copy last, wins over upstream) ---

COPY --from=ctx / /

### --- housekeeping ---

RUN rm -rf /var/cache/* /var/log/* /tmp/* 2>/dev/null || true

## Metadata for the deployment info screen
RUN mkdir -p /etc/surface-niri && \
    SURFACE_KERNEL="$(rpm -q kernel-surface --qf '%{VERSION}-%{RELEASE}' 2>/dev/null || echo unknown)" && \
    . /usr/lib/os-release 2>/dev/null; \
    printf 'IMAGE=surface-niri\nFEDORA=%s\nSURFACE_KERNEL=%s\nBASE=%s\n' \
      "${VERSION_ID:-45}" "$SURFACE_KERNEL" "${BASE_IMAGE}" \
      > /etc/surface-niri/release-info

RUN /usr/bin/systemctl preset-all 2>/dev/null || true
