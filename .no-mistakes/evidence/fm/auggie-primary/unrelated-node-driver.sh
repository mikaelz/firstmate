#!/usr/bin/env bash
set -eu
node -e 'setInterval(()=>{},1000)' &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
. bin/fm-session-lock-lib.sh
comm=$(ps -p "$pid" -o comm=)
args=$(ps -p "$pid" -o args=)
fm_auggie_process_matches "$comm" "$args" "$pid" && rc=0 || rc=$?
printf 'Unrelated real Node matcher: %s (expected rejected=1)\n' "$rc"
[ "$rc" -eq 1 ]
printf '%s\n' "$pid" > .l/state/.lock
fm_session_lock_inspect "$PWD/.l/state"
printf 'Lock inspection: %s, live harness: %s (expected unknown/false for existing non-harness process)\n' "$FM_LOCK_INSPECT_STATE" "$FM_LOCK_INSPECT_LIVE_HARNESS"
[ "$FM_LOCK_INSPECT_STATE" = unknown ]
[ "$FM_LOCK_INSPECT_LIVE_HARNESS" = false ]
