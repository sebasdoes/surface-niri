#!/bin/bash
set -e
cd /root/surface-niri
git add -A
git -c user.name=Hermes -c user.email=hermes@akiha.nl commit -qm "slim: DMS 2.1.2 via duxlabs/dms COPR (team channel, avengemedia deprecated; Fedora package stuck at 1.4.4) + version>=2 assert"
GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/root/.git-askpass.sh git push origin main
source /root/.hermes/.env
sleep 20
curl -sL -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/sebasdoes/surface-niri/actions/workflows/build-image-slim.yml/runs?per_page=1" \
  | grep -oE '"(id|head_sha|status)": ("[^"]*"|[0-9]*)' | head -3
