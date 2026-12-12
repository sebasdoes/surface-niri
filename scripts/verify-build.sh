#!/bin/bash
set -e
export CONTAINERS_STORAGE_CONF=/root/.config/containers/storage.conf
podman build --layers --network=host -f /root/surface-niri/Containerfile -t localhost/surface-niri:local /root/surface-niri
podman run --rm --entrypoint /bin/sh localhost/surface-niri:local -c '
rpm -q kernel-surface iptsd surface-control niri ly toolbox
ls -l /usr/lib/systemd/system/multi-user.target.wants/ly@tty2.service /usr/share/wayland-sessions/
'
echo VERIFY_OK
