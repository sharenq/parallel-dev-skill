#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/common.sh"

project="${1:-}"
_require_project "$project"
state="$(_project_state_file "$project")"
[[ -f "$state" ]] || { echo "[parallel-dev] no running state for $project"; exit 0; }

server_pid="$(python3 - <<PY
import json; d=json.load(open('$state')); print(d.get('serverPid',''))
PY
)"
client_pid="$(python3 - <<PY
import json; d=json.load(open('$state')); print(d.get('clientPid',''))
PY
)"
tunnel_pid="$(python3 - <<PY
import json; d=json.load(open('$state')); print(d.get('tunnelPid',''))
PY
)"

_stop_pid "$server_pid"
_stop_pid "$client_pid"
_stop_pid "$tunnel_pid"
rm -f "$state"
echo "[parallel-dev] down: $project"
