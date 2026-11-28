#!/usr/bin/env bash
set -eu
root=$PWD
lab=$root/.l
evidence=~/Dropbox/no-mistakes-evidence/01M8GJMXRFGRGNGBEP63X3PZZ6
export TMUX_TMPDIR=$lab/tmux
pid=$(tmux -L fm-lab display-message -p -t primary '#{pane_pid}')
. bin/fm-session-lock-lib.sh
printf 'Real Auggie 1.2.3, Linux, relative entrypoint, pane 110x30\n'
ps -p "$pid" -o pid=,comm=,args=
answer=$(bash bin/fm-harness.sh ancestry "$pid")
printf 'harness ancestry: %s\n' "$answer"
[ "$answer" = 'comm auggie' ]
printf '%s\n' "$pid" > "$lab/state/.lock"
fm_session_lock_inspect "$lab/state"
printf 'lock inspection: %s, live harness: %s\n' "$FM_LOCK_INSPECT_STATE" "$FM_LOCK_INSPECT_LIVE_HARNESS"
[ "$FM_LOCK_INSPECT_STATE" = held ]
fm_session_lock_pid_blocks_reclaim "$pid"
printf 'reclaim blocked for verified holder\n'
tmux -L fm-lab capture-pane -p -t primary > "$evidence/auggie-pane.txt"
tmux -L fm-lab new-session -d -x 110 -y 30 -s deleted -c "$root" -e FM_HOME="$lab" "cd .l/runtime && exec node ../auggie --offline --no-session --no-extensions --no-skills --no-rules --no-prompt-templates --no-themes --augment-cache-dir $lab/cache2 --log-file $lab/auggie2.log"
