#!/usr/bin/env bash
# targets/helios/down.sh — stop mysqld first, then lineairdb-server. Safe when already down.
# Deliberately NOT scripts/stop_{mysql,server}.sh: those pkill -9 by binary-path pattern,
# which would also kill the :3306 MySQL baseline (same mysqld binary).
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

log "stopping helios mysqld (:$PORT)"
kill_by_pidfile "$MYSQL_PIDFILE"
log "stopping lineairdb-server (:$SERVER_PORT)"
kill_by_pidfile "$SERVER_PIDFILE"
