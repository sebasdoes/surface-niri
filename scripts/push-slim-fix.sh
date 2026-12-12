#!/bin/bash
set -e
cd /root/surface-niri
git add -A
git -c user.name=Hermes -c user.email=hermes@akiha.nl commit -qm "slim: owned dracut config (coreos hostonly initramfs had no storage drivers — laptop hung in initqueue); keep afterburn (targets Want afterburn-sshkeys.target)"
GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/root/.git-askpass.sh git push origin main
source /root/.hermes/.env
sleep 20
curl -sL -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/sebasdoes/surface-niri/actions/workflows/build-image-slim.yml/runs?per_page=1" \
  | grep -oE '"(id|head_sha|status)": ("[^"]*"|[0-9]*)' | head -3
