#!/usr/bin/env bash
# targets/mysql/env.sh — single MySQL (InnoDB) baseline config.
# Sourced by up/down for config; run directly to print KEY=value for the driver.
# Reuses Helios's mysqld without the LineairDB plugin (docs/run-benchmarks.md §4-2).
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/_common.sh"

TARGET=mysql
HOST=127.0.0.1
PORT=3306
EXTERNAL=true            # harness owns lifecycle → benchrun.py uses --external-server
MYSQLD="$HELIOS_HOME/build/runtime_output_directory/mysqld"
DATADIR="${MYSQL_DATADIR:-$HELIOS_HOME/build/data_3306}"
SOCKET="$RUN_DIR/mysql.sock"
PIDFILE="$RUN_DIR/mysql.pid"
LOGFILE="$RUN_DIR/mysql.log"
DSN="mysql://root@$HOST:$PORT"

# Print machine-readable env only when executed directly (not when sourced).
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  printf '%s\n' "TARGET=$TARGET" "HOST=$HOST" "PORT=$PORT" "EXTERNAL=$EXTERNAL" "DSN=$DSN"
fi
