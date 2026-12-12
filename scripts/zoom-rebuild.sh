#!/bin/bash
set -e
cd /root/surface-niri
git add -A
git -c user.name=Hermes -c user.email=hermes@akiha.nl commit -qm "niri-zoom upstream now ships niri-zoomd+niri-zoomctl; fix release build to match"
GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/root/.git-askpass.sh git push origin main
source /root/.hermes/.env
curl -s -o /dev/null -w 'dispatch HTTP %{http_code}\n' -X POST \
  -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/sebasdoes/surface-niri/actions/workflows/build-niri-zoom.yml/dispatches" \
  -d '{"ref":"main"}'
sleep 20
curl -sL -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/sebasdoes/surface-niri/actions/workflows/build-niri-zoom.yml/runs?per_page=1" \
  | grep -oE '"(id|head_sha|status)": *("[^"]*"|[0-9]*)' | head -3
