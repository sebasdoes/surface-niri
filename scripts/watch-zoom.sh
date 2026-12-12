#!/bin/bash
set -e
source /root/.hermes/.env
run=48970676554
for i in $(seq 1 60); do
  status=$(curl -s -H "Authorization: Bearer $GITHUB_TOKEN" \
    "https://api.github.com/repos/sebasdoes/surface-niri/actions/runs/$run" \
    | sed -n 's/.*"status": *"\([^"]*\)".*"conclusion": *\([^,}]*\).*/\1 \2/p')
  if printf '%s' "$status" | grep -q completed; then
    echo "ZOOM_RUN_DONE $status"
    exit 0
  fi
  sleep 45
done
echo "ZOOM_RUN_TIMEOUT $status"
