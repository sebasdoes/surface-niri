#!/bin/bash
set -e
cd /root/surface-niri
git add -A
git -c user.name=Hermes -c user.email=hermes@akiha.nl commit -qm "add Hyprland session (kambiz/hyprland-stack COPR fc45) + wlr portal config; second session alongside Niri"
GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/root/.git-askpass.sh git push origin main
echo PUSHED
