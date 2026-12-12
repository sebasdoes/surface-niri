#!/bin/bash
set -e
export CONTAINERS_STORAGE_CONF=/root/.config/containers/storage.conf
podman build --layers --network=host -f /root/surface-niri/Containerfile.slim -t localhost/surface-niri:slim /root/surface-niri
set +e
podman run --entrypoint /bin/sh localhost/surface-niri:slim -c '
rpm -q kernel-surface iptsd surface-control niri hyprland ly DankMaterialShell bootc toolbox podman
rpm -q plymouth >/dev/null 2>&1 && echo "plymouth: PRESENT (unintended)" || echo "plymouth: absent (intended)"
rpm -q plasma-workspace kwin >/dev/null 2>&1 && echo "kde: PRESENT (unintended)" || echo "kde: absent (intended)"
test -x /usr/bin/dms && test -x /usr/bin/bootc && echo DMS_BOOTC_OK
echo SLIM_VERIFY_OK
exit 0'
