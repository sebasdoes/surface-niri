#!/bin/bash
set -e
docker run --rm rust:1-bookworm bash -c '
  git clone -q --depth 1 https://github.com/fairyglade/ly /src
  cd /src
  sed -n "520,700p" src/auth.zig
'
