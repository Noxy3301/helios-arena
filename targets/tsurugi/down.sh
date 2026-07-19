#!/usr/bin/env bash
# targets/tsurugi/down.sh — stop tsurugidb. Safe when already down.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

[ -x "$TGCTL" ] || { log "tgctl missing — nothing to stop"; exit 0; }
log "stopping tsurugi (:$PORT)"
"$TGCTL" shutdown || true
