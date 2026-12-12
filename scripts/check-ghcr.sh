#!/bin/bash
set -e
tok=$(curl -s "https://ghcr.io/token?scope=repository:sebasdoes/surface-niri:pull")
T=$(printf '%s' "$tok" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
printf 'anonymous-manifest HTTP '
curl -s -o /tmp/sniri-manifest.json -w '%{http_code}\n' \
  -H "Authorization: Bearer $T" \
  -H "Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json" \
  https://ghcr.io/v2/sebasdoes/surface-niri/manifests/latest
head -c 400 /tmp/sniri-manifest.json; echo
