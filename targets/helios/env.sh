#!/usr/bin/env bash
# targets/helios/env.sh — Helios itself: lineairdb-server (:9999) + mysqld+plugin (:3307).
# Sourced by the others for config; run directly to print KEY=value for the driver.
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/_common.sh"

TARGET=helios
HOST=127.0.0.1
PORT=3307                 # mysqld + ha_lineairdb plugin (query layer)
SERVER_PORT=9999          # lineairdb-server (storage layer)
EXTERNAL=true
LINEAIRDB_BIN="$HELIOS_HOME/build/server/lineairdb-server"
MYSQLD="$HELIOS_HOME/build/runtime_output_directory/mysqld"
PLUGIN_SO="$HELIOS_HOME/build/plugin_output_directory/ha_lineairdb_storage_engine.so"
BENCHBASE_JAR="$HELIOS_HOME/bench/benchbase-mysql/benchbase.jar"
# Helios's own start scripts write these pidfiles (their convention, /tmp):
SERVER_PIDFILE=/tmp/lineairdb_server.pid
MYSQL_PIDFILE=/tmp/mysql.pid          # written by mysqld --pid-file (port 3307 default)
DSN="mysql://root@$HOST:$PORT"

# Print machine-readable env only when executed directly (not when sourced).
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  printf '%s\n' "TARGET=$TARGET" "HOST=$HOST" "PORT=$PORT" "EXTERNAL=$EXTERNAL" "DSN=$DSN"
fi
