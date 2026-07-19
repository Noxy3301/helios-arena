#!/usr/bin/env bash
# targets/helios/up.sh — 2-stage start: lineairdb-server (:9999), then mysqld+plugin (:3307).
# Reuses Helios's own start scripts: start_mysql.sh owns a 5-step dance (boot with InnoDB,
# INSTALL both plugins, restart with lineairdb as the default engine, point it at the
# storage server) that must not be duplicated here.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"
mkdir -p "$RUN_DIR"

{ [ -x "$LINEAIRDB_BIN" ] && [ -x "$MYSQLD" ]; } || { log "binaries missing — run setup.sh first"; exit 1; }

# Stage 1: storage server.
if port_listening "$HOST" "$SERVER_PORT"; then
  pid="$(cat "$SERVER_PIDFILE" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    log "lineairdb-server already up on :$SERVER_PORT (ours)"
  else
    log "port $SERVER_PORT occupied by a process we didn't start — refusing"; exit 1
  fi
else
  log "starting lineairdb-server (:$SERVER_PORT)"
  bash "$HELIOS_HOME/scripts/start_server.sh" >> "$RUN_DIR/helios-server-start.log" 2>&1
  wait_for_port "$HOST" "$SERVER_PORT" 30 "$(cat "$SERVER_PIDFILE" 2>/dev/null)" \
    || { log "startup failed — see $RUN_DIR/helios-server-start.log"; exit 1; }
fi

# Stage 2: query layer.
if port_listening "$HOST" "$PORT"; then
  pid="$(cat "$MYSQL_PIDFILE" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    log "helios mysqld already up on :$PORT (ours) — nothing to do"; exit 0
  fi
  log "port $PORT occupied by a process we didn't start — refusing"; exit 1
fi
log "starting mysqld+plugin (:$PORT)"
# timeout guard: start_mysql.sh loops on mysqladmin ping and would hang forever if mysqld dies.
timeout -k 5 180 bash "$HELIOS_HOME/scripts/start_mysql.sh" --mysqld-port "$PORT" \
  --server-host "$HOST" --server-port "$SERVER_PORT" >> "$RUN_DIR/helios-mysql-start.log" 2>&1 \
  || { log "start_mysql.sh failed — see $RUN_DIR/helios-mysql-start.log"; exit 1; }
wait_for_port "$HOST" "$PORT" 30 || { log "startup failed — see $RUN_DIR/helios-mysql-start.log"; exit 1; }
