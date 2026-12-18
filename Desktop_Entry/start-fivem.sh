#!/usr/bin/env bash

set -u

BASE="${FIVEM_BASE:-$HOME/Games/FiveM}"
BUILD="$BASE/build"
PREFIX="$BASE/pfx-fivem"
CLIENT="$BASE/client/FiveM.exe"
LOG="$BASE/fivem-launch.log"

fail() {
    echo "Error: $1" >&2
    if command -v notify-send >/dev/null 2>&1; then
        notify-send "FiveM" "$1"
    fi
    exit 1
}

[ -x "$BUILD/wine" ] || fail "Wine is not built: $BUILD/wine not found."
[ -d "$PREFIX" ]     || fail "Wine prefix not found: $PREFIX"
[ -f "$CLIENT" ]     || fail "FiveM client not found: $CLIENT"

cd "$BUILD" || fail "Cannot enter $BUILD"

export WINEPREFIX="$PREFIX"
export WINEDLLOVERRIDES="dxgi,d3d11,d3d10core,d3d9=n,b"
export CitizenFX_NoTenUI=1

# Stop leftover Wine processes from an earlier run (a stale launcher
# can make the Rockstar launcher check time out).
./server/wineserver -k 2>/dev/null || true

exec ./wine "$CLIENT" "$@" >"$LOG" 2>&1
