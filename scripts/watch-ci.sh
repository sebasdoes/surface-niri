#!/bin/bash
set -e
source /root/.hermes/.env
run="${1:?usage: watch-ci.sh <run_id>}"
for i in $(seq 1 60); do
  status=$(curl -s -H "Authorization: Bearer $GITHUB_TOKEN" \
    "https://api.github.com/repos/sebasdoes/surface-niri/actions/runs/$run" \
    | sed -n 's/.*"status": *"\([a-z_]*\)".*"conclusion": *\(null\|"[a-z_]*"\).*/\1 \2/p' | head -1)
  if printf '%s' "$status" | grep -q "^completed"; then
    echo "CI_RUN_DONE run=$run $status"
    exit 0
  fi
  sleep 45
done
echo "CI_RUN_TIMEOUT run=$run $status"
