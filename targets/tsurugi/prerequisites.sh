#!/usr/bin/env bash
# targets/tsurugi/prerequisites.sh — build/runtime deps via upstream apt-install.sh (sudo).
# Upstream's script installs directly (no dry-run mode), so unlike mysql/ there is
# no check-only default here; review $DIST_SRC/apt-install.sh before running.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

fetch_dist
log "running upstream apt-install.sh (sudo)"
sudo "$DIST_SRC/apt-install.sh"
