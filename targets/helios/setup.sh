#!/usr/bin/env bash
# targets/helios/setup.sh — build lineairdb-server, mysqld+plugin, and the BenchBase jar.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

if [ -x "$LINEAIRDB_BIN" ] && [ -x "$MYSQLD" ] && [ -f "$PLUGIN_SO" ] && [ -f "$BENCHBASE_JAR" ]; then
  log "helios already built — nothing to do"; exit 0
fi

log "building helios (server + mysqld + plugin) — this takes a while"
(cd "$HELIOS_HOME" && git submodule update --init --recursive && bash scripts/build.sh)

# The BenchBase jar is the shared harness client; benchrun.py expects it at this path.
[ -f "$BENCHBASE_JAR" ] || (cd "$HELIOS_HOME" && python3 bench/bin/build_benchbase.py)
