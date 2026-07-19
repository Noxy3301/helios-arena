#!/usr/bin/env bash
# targets/helios/prerequisites.sh — build deps for lineairdb-server + mysqld + benchbase.jar.
# Default: check and report (no sudo). --install: apt-get the missing ones.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

# bzip2 extracts the boost tarball; maven is NOT needed (BenchBase ships its own mvnw).
PKGS=(build-essential cmake ninja-build protobuf-compiler libprotobuf-dev
      libssl-dev pkg-config libncurses-dev libnuma-dev libtirpc-dev
      bison flex libjemalloc2 bzip2 git python3 unzip wget)

missing="$(apt_missing "${PKGS[@]}")"
if [ -n "$missing" ]; then
  if [ "${1:-}" = "--install" ]; then
    # shellcheck disable=SC2086 — word splitting over package names is intended
    sudo apt-get install -y $missing
  else
    log "missing packages:"; printf '  %s\n' $missing >&2
    log "run '$0 --install' to install them (sudo)"; exit 1
  fi
fi

# The BenchBase fork's POM requires a Java 23+ JDK (apt has none; sdkman: sdk install java 23-open).
major="$(javac -version 2>&1 | sed -En 's/^javac ([0-9]+).*/\1/p')"
[[ "$major" =~ ^[0-9]+$ ]] && ((major >= 23)) \
  || { log "Java 23+ JDK required (javac found: $(javac -version 2>&1 | head -1 || echo none))"; exit 1; }
log "all prerequisites installed"
