#!/bin/bash
set -e
cd /root/surface-niri
git add -A
git -c user.name=Hermes -c user.email=hermes@akiha.nl commit -qm "slim: mask systemd-remount-fs.service (composefs overlay root rejects reconfigure; unit is a no-op failure on every boot otherwise)"
GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/root/.git-askpass.sh git push origin main
source /root/.hermes/.env
sleep 20
curl -sL -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/sebasdoes/surface-niri/actions/workflows/build-image-slim.yml/runs?per_page=1" \
  | grep -oE '"(id|head_sha|status)": ("[^"]*"|[0-9]*)' | head -3
