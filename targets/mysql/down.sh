#!/usr/bin/env bash
# targets/mysql/down.sh — stop the MySQL baseline. Safe when already down.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

log "stopping mysql (:$PORT)"
kill_by_pidfile "$PIDFILE"
