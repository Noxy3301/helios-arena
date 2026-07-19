#!/usr/bin/env bash
# targets/tsurugi/env.sh — Tsurugi (single-node in-memory RDBMS) config.
# Sourced by the others for config; run directly to print KEY=value for the driver.
# Tsurugi speaks its own protocol (not MySQL/Postgres wire): clients are
# Tsubakuro/Iceaxe/its JDBC driver — BenchBase's mysql/postgres profiles do NOT connect.
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/_common.sh"

TARGET=tsurugi
HOST=127.0.0.1
PORT=12345               # stream_endpoint (TCP). Upstream default is DISABLED; setup.sh enables it.
EXTERNAL=true
VERSION=1.11.2           # keep in lockstep with the third_party/tsurugi tag
INSTALL_ROOT="$ARENA_ROOT/.install/tsurugi"
DIST_TAR="$INSTALL_ROOT/tsurugidb-$VERSION.tar.gz"
DIST_SRC="$INSTALL_ROOT/tsurugidb-$VERSION"
export TSURUGI_HOME="$INSTALL_ROOT/tsurugi"   # --symbolic link to tsurugi-$VERSION; tgctl REQUIRES this env var
TGCTL="$TSURUGI_HOME/bin/tgctl"
DSN="jdbc:tsurugi:tcp://$HOST:$PORT"

# fetch_dist — download + extract the official installation archive (no sudo).
# GitHub's auto-generated "Source code" archives lack files needed to install;
# the release asset is the documented path (docs/getting-started.md in third_party/tsurugi).
fetch_dist() {
  mkdir -p "$INSTALL_ROOT"
  if [ ! -f "$DIST_TAR" ]; then
    log "downloading tsurugidb $VERSION"
    wget -q -O "$DIST_TAR.part" \
      "https://github.com/project-tsurugi/tsurugidb/releases/download/$VERSION/tsurugidb-$VERSION.tar.gz"
    mv "$DIST_TAR.part" "$DIST_TAR"
  fi
  [ -d "$DIST_SRC" ] || { log "extracting $(basename "$DIST_TAR")"; tar -xzf "$DIST_TAR" -C "$INSTALL_ROOT"; }
}

# Print machine-readable env only when executed directly (not when sourced).
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  printf '%s\n' "TARGET=$TARGET" "HOST=$HOST" "PORT=$PORT" "EXTERNAL=$EXTERNAL" "DSN=$DSN"
fi
