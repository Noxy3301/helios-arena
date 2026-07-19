# targets/_common.sh — shared helpers, SOURCED by each target's env.sh.
ARENA_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HELIOS_HOME="$ARENA_ROOT/third_party/helios"
RUN_DIR="$ARENA_ROOT/.run"          # pidfiles/logs/sockets (gitignored)

log() { printf '[%s] %s\n' "$(date +%T)" "$*" >&2; }   # stderr: keeps env.sh stdout clean

# port_listening HOST PORT — 0 if something accepts. Uses a private fd, not caller's 3.
port_listening() {
  local fd
  { exec {fd}<>"/dev/tcp/$1/$2"; } 2>/dev/null || return 1
  exec {fd}>&-
  return 0
}

# wait_for_port HOST PORT [TIMEOUT] [PID] — block until accept; fail fast if PID dies.
wait_for_port() {
  local host="$1" port="$2" timeout="${3:-30}" pid="${4:-}" i
  for ((i = 1; i <= timeout; i++)); do
    port_listening "$host" "$port" && { log "  $host:$port up (${i}s)"; return 0; }
    if [ -n "$pid" ] && ! kill -0 "$pid" 2>/dev/null; then
      log "  pid $pid exited before $port came up"; return 1
    fi
    sleep 1
  done
  log "  $host:$port NOT UP after ${timeout}s"; return 1
}

# apt_missing PKG... — print the packages that are not installed yet.
apt_missing() {
  local p; for p in "$@"; do dpkg -s "$p" > /dev/null 2>&1 || echo "$p"; done
}

# write_pid PIDFILE PID — record a launched process so down.sh can stop it.
write_pid() { echo "$2" > "$1"; }

# kill_by_pidfile PIDFILE — stop by pidfile; safe (no-op) when already down.
kill_by_pidfile() {
  local pidfile="$1" pid i
  [ -f "$pidfile" ] || { log "  no pidfile $pidfile (already down?)"; return 0; }
  pid="$(cat "$pidfile" 2>/dev/null || true)"
  rm -f "$pidfile"                                   # drop first: even if kill races, state is clean
  [[ "$pid" =~ ^[0-9]+$ ]] || { log "  bad pid '$pid'"; return 0; }
  kill -0 "$pid" 2>/dev/null || { log "  pid $pid not running"; return 0; }
  kill "$pid" 2>/dev/null || true
  for ((i = 1; i <= 30; i++)); do kill -0 "$pid" 2>/dev/null || break; sleep 1; done
  if kill -0 "$pid" 2>/dev/null; then log "  pid $pid still alive — KILL"; kill -9 "$pid" 2>/dev/null || true; fi
  log "  stopped pid $pid"
}
