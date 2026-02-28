#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/common.sh"

project_input="${1:-}"
project="$(_resolve_project "$project_input")"

path="$(_project_field "$project" path 2>/dev/null || true)"
[[ -d "$path" ]] || _die "invalid project path: $path"

server_cmd="$(_project_field "$project" commands.server 2>/dev/null || true)"
client_cmd="$(_project_field "$project" commands.client 2>/dev/null || true)"
tunnel_cmd="$(_project_field "$project" tunnel 2>/dev/null || true)"
server_port="$(_project_field "$project" ports.server 2>/dev/null || true)"
client_port="$(_project_field "$project" ports.client 2>/dev/null || true)"

# basic port conflict check against tracked states
for st in "$PROJECT_STATE_DIR"/*.json; do
  [[ -f "$st" ]] || continue
  other="$(basename "$st" .json)"
  [[ "$other" == "$project" ]] && continue
  oserver="$(python3 - <<PY
import json
try:
 d=json.load(open('$st')); print(d.get('serverPort',''))
except: print('')
PY
)"
  oclient="$(python3 - <<PY
import json
try:
 d=json.load(open('$st')); print(d.get('clientPort',''))
except: print('')
PY
)"
  [[ -n "$server_port" && "$server_port" == "$oserver" ]] && _die "server port conflict with $other ($server_port)"
  [[ -n "$client_port" && "$client_port" == "$oclient" ]] && _die "client port conflict with $other ($client_port)"
done

server_pid=""
client_pid=""
tunnel_pid=""

if [[ -n "$server_cmd" ]]; then server_pid="$(_start_bg "$project" server "$server_cmd" "$path")"; fi
if [[ -n "$client_cmd" ]]; then client_pid="$(_start_bg "$project" client "$client_cmd" "$path")"; fi
if [[ -n "$tunnel_cmd" ]]; then tunnel_pid="$(_start_bg "$project" tunnel "$tunnel_cmd" "$path")"; fi

sleep 0.8
for p in "$server_pid" "$client_pid" "$tunnel_pid"; do
  [[ -z "$p" ]] && continue
  _is_pid_alive "$p" || _die "failed to start process (pid $p exited)"
done

state="$(_project_state_file "$project")"
python3 - <<PY
import json,time
state={
 'project':'$project','path':'$path','serverPid':'$server_pid','clientPid':'$client_pid','tunnelPid':'$tunnel_pid',
 'serverPort':'$server_port','clientPort':'$client_port','startedAt':int(time.time())
}
open('$state','w').write(json.dumps(state,indent=2))
PY

echo "[parallel-dev] up: $project"
[[ "$project_input" != "$project" ]] && echo "- alias: $project_input -> $project"
echo "- local: http://localhost:${client_port:-unknown}"
echo "- logs: $LOG_DIR/${project}-*.log"
