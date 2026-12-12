#!/bin/bash
set -e
export CONTAINERS_STORAGE_CONF=/root/.config/containers/storage.conf
podman build --layers --network=host -f /root/surface-niri/Containerfile -t localhost/surface-niri:local /root/surface-niri
podman run --rm --entrypoint /bin/sh localhost/surface-niri:local -c '
rpm -q kernel-surface iptsd surface-control niri ly toolbox
test -f /usr/lib/systemd/system/display-manager.service && echo DM_UNIT_OK
ls -l /usr/share/wayland-sessions/
'
echo VERIFY_OK
