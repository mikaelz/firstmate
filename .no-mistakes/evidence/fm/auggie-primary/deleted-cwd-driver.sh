#!/usr/bin/env bash
set -eu
lab=$PWD/.l
mkdir -p "$lab/gone"
printf 'setInterval(()=>{},1000);\n' > "$lab/gone/hold.cjs"
(cd "$lab/gone" && exec node ./hold.cjs) &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
# Wait for Node to load the fixture before deleting its launch directory.
for attempt in $(seq 1 50); do
  [ "$(ps -p "$pid" -o comm=)" = node ] && break
  sleep 0.02
done
sleep 0.2
rm "$lab/gone/hold.cjs"
rmdir "$lab/gone"
. bin/fm-session-lock-lib.sh
comm=$(ps -p "$pid" -o comm=)
args=$(ps -p "$pid" -o args=)
printf 'Real Node with synthetic relative script, deleted cwd; native lsof, no process-data mocks\n'
ps -p "$pid" -o pid=,comm=,args=
lsof -a -p "$pid" -d cwd -Fn 2>/dev/null
fm_auggie_process_matches "$comm" "$args" "$pid" && rc=0 || rc=$?
printf 'Current matcher: %s (expected unknown=2)\n' "$rc"
[ "$rc" -eq 2 ]
printf '%s\n' "$pid" > "$lab/state/.lock"
fm_session_lock_inspect "$lab/state"
printf 'Persisted holder inspection: %s\n' "$FM_LOCK_INSPECT_STATE"
[ "$FM_LOCK_INSPECT_STATE" = unknown ]
fm_session_lock_pid_blocks_reclaim "$pid"
printf 'Unresolved live holder protected from reclaim\n'
. "$lab/previous-auggie-lib.sh"
fm_auggie_process_matches "$comm" "$args" "$pid" && previous=0 || previous=$?
printf 'Previous matcher on identical live process: %s (regression expected=1)\n' "$previous"
[ "$previous" -eq 1 ]
