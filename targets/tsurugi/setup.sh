#!/usr/bin/env bash
# targets/tsurugi/setup.sh — fetch the official archive, build+install into .install/,
# enable the TCP endpoint. The archive's install.sh COMPILES Tsurugi locally (that is
# the documented path — hence prerequisites.sh first). No sudo here.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/env.sh"

[ -x "$TGCTL" ] && { log "tsurugi already installed at $TSURUGI_HOME — nothing to do"; exit 0; }

fetch_dist
log "building + installing tsurugi $VERSION (compiles locally — takes a while)"
# Upstream's apt-install.sh provides openjdk-17; prefer it over any newer PATH java —
# the archive's bundled Gradle cannot parse class files newer than Java 21.
J17=/usr/lib/jvm/java-17-openjdk-amd64
[ -d "$J17" ] && export JAVA_HOME="$J17" PATH="$J17/bin:$PATH"
(cd "$DIST_SRC" && ./install.sh --prefix="$INSTALL_ROOT" --symbolic)

# BenchBase/JDBC connect over TCP, but upstream ships stream_endpoint disabled.
INI="$TSURUGI_HOME/var/etc/tsurugi.ini"
if grep -q '^\[stream_endpoint\]' "$INI"; then
  grep -A3 '^\[stream_endpoint\]' "$INI" | grep -q 'enabled=true' || \
    sed -i '/^\[stream_endpoint\]/a\    enabled=true' "$INI"
else
  printf '\n[stream_endpoint]\n    enabled=true\n' >> "$INI"
fi
log "installed: $TSURUGI_HOME (stream_endpoint enabled on :$PORT)"
