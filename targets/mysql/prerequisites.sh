#!/usr/bin/env bash
# targets/mysql/prerequisites.sh — system packages for building Helios's mysqld.
# Default: check and report (no sudo). --install: apt-get the missing ones —
# prerequisites.sh is the ONLY script in a target allowed to sudo.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

PKGS=(build-essential cmake ninja-build protobuf-compiler libprotobuf-dev
      libssl-dev pkg-config libncurses-dev libnuma-dev libtirpc-dev
      bison flex libjemalloc2 unzip wget)

missing="$(apt_missing "${PKGS[@]}")"
[ -z "$missing" ] && { log "all prerequisites installed"; exit 0; }

if [ "${1:-}" = "--install" ]; then
  # shellcheck disable=SC2086 — word splitting over package names is intended
  sudo apt-get install -y $missing
else
  log "missing packages:"; printf '  %s\n' $missing >&2
  log "run '$0 --install' to install them (sudo)"; exit 1
fi
