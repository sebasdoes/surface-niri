#!/bin/bash
set -e
source /root/.hermes/.env
run=48969472730
for i in $(seq 1 60); do
  status=$(curl -s -H "Authorization: Bearer $GITHUB_TOKEN" \
    "https://api.github.com/repos/sebasdoes/surface-niri/actions/runs/$run" \
    | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d["status"],d["conclusion"] or "-")')
  set -- $status
  if [ "$1" = "completed" ]; then
    echo "CI_RUN_DONE status=$1 conclusion=$2"
    exit 0
  fi
  sleep 60
done
echo "CI_RUN_TIMEOUT still $status"
