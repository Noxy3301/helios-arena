#!/usr/bin/env bash
# targets/tsurugi/up.sh — start tsurugidb via tgctl. Idempotent.
# tgctl owns the daemon lifecycle, so no pidfile here — down.sh asks tgctl too.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"
mkdir -p "$RUN_DIR"

[ -x "$TGCTL" ] || { log "tgctl missing at $TGCTL — run setup.sh first"; exit 1; }

if port_listening "$HOST" "$PORT"; then
  if "$TGCTL" status 2>/dev/null | grep -qiE 'running|starting'; then
    log "tsurugi already up on :$PORT — nothing to do"; exit 0
  fi
  log "port $PORT occupied by a process we didn't start — refusing"; exit 1
fi

log "starting tsurugidb (:$PORT)"
# Redirect: the daemon inherits these fds — without this, invoking up.sh over ssh
# hangs forever (ssh waits for the daemon to release the pipe).
# `|| true`: tgctl start exits nonzero when boot confirmation exceeds its 10s limit,
# which is normal on a datastore with data (log recovery); our port wait decides.
"$TGCTL" start >> "$RUN_DIR/tsurugi.log" 2>&1 || true
wait_for_port "$HOST" "$PORT" 180 || { log "startup failed — try '$TGCTL status' and $TSURUGI_HOME/var/log"; exit 1; }
