#!/usr/bin/env bash
# targets/mysql/setup.sh — ensure the mysqld binary exists. The baseline reuses
# Helios's own mysqld (started without the plugin), so this triggers the Helios build.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

[ -x "$MYSQLD" ] && { log "mysqld already built — nothing to do"; exit 0; }

log "building Helios (provides mysqld) — this takes a while"
(cd "$HELIOS_HOME" && git submodule update --init --recursive && bash scripts/build.sh)
