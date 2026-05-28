#!/usr/bin/env bash
# targets/mysql/up.sh — start single MySQL (InnoDB) on :3306. Idempotent.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"
mkdir -p "$RUN_DIR"

if port_listening "$HOST" "$PORT"; then
  pid="$(cat "$PIDFILE" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    log "mysql already up on :$PORT (ours) — nothing to do"; exit 0
  fi
  log "port $PORT occupied by a process we didn't start — refusing"; exit 1
fi

[ -x "$MYSQLD" ] || { log "mysqld missing at $MYSQLD — build Helios first (docs/run-benchmarks.md §3)"; exit 1; }

if [ ! -f "$DATADIR/ibdata1" ]; then        # first run only: init an insecure datadir
  log "initializing datadir $DATADIR"
  mkdir -p "$DATADIR"
  "$MYSQLD" --initialize-insecure --user="${USER:-$(id -un)}" --datadir="$DATADIR"
fi

log "starting mysqld (InnoDB) on :$PORT"
nohup "$MYSQLD" --datadir="$DATADIR" \
  --socket="$SOCKET" --port="$PORT" \
  --default-storage-engine=InnoDB \
  --max-connections=16384 --open-files-limit=65535 --table-open-cache=8192 \
  --disable-log-bin > "$LOGFILE" 2>&1 &
write_pid "$PIDFILE" "$!"

wait_for_port "$HOST" "$PORT" 30 "$!" || { log "startup failed — see $LOGFILE"; exit 1; }
