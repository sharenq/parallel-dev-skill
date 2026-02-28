#!/usr/bin/env bash
set -euo pipefail

PARALLEL_DEV_HOME="${PARALLEL_DEV_HOME:-$HOME/.parallel-dev}"
PARALLEL_DEV_REGISTRY="${PARALLEL_DEV_REGISTRY:-$HOME/workspace/ops/project-registry.json}"
STATE_DIR="$PARALLEL_DEV_HOME/state"
PROJECT_STATE_DIR="$STATE_DIR/projects"
TASK_STATE_DIR="$STATE_DIR/tasks"
LOG_DIR="$PARALLEL_DEV_HOME/logs"

mkdir -p "$PROJECT_STATE_DIR" "$TASK_STATE_DIR" "$LOG_DIR"

_die() { echo "[parallel-dev] $*" >&2; exit 1; }

_require_registry() {
  [[ -f "$PARALLEL_DEV_REGISTRY" ]] || _die "registry not found: $PARALLEL_DEV_REGISTRY"
}

_resolve_project() {
  local input="${1:-}"
  [[ -n "$input" ]] || _die "missing project name"
  _require_registry

  python3 - "$PARALLEL_DEV_REGISTRY" "$input" <<'PY'
import json,sys
registry_path, raw = sys.argv[1], sys.argv[2]
with open(registry_path) as f:
    data = json.load(f)
projects = data.get('projects', data)
aliases = data.get('aliases', {})
if raw in projects:
    print(raw)
    raise SystemExit(0)
key = aliases.get(raw)
if key and key in projects:
    print(key)
    raise SystemExit(0)
raise SystemExit(2)
PY
}

_project_json() {
  local project="$1"
  python3 - "$PARALLEL_DEV_REGISTRY" "$project" <<'PY'
import json,sys
p, name = sys.argv[1], sys.argv[2]
with open(p) as f:
    data=json.load(f)
projects = data.get('projects', data)
obj = projects.get(name)
if not obj:
    sys.exit(2)
print(json.dumps(obj))
PY
}

_project_field() {
  local project="$1" field="$2"
  python3 - "$(_project_json "$project")" "$field" <<'PY'
import json,sys
obj=json.loads(sys.argv[1]); field=sys.argv[2]
cur=obj
for part in field.split('.'):
    if isinstance(cur, dict) and part in cur:
        cur=cur[part]
    else:
        sys.exit(3)
if isinstance(cur, (dict,list)):
    print(json.dumps(cur))
elif cur is None:
    print("")
else:
    print(cur)
PY
}

_project_state_file() { echo "$PROJECT_STATE_DIR/$1.json"; }

_is_pid_alive() {
  local pid="${1:-}"
  [[ -n "$pid" ]] || return 1
  kill -0 "$pid" 2>/dev/null
}

_stop_pid() {
  local pid="${1:-}"
  [[ -n "$pid" ]] || return 0
  if _is_pid_alive "$pid"; then
    kill "$pid" 2>/dev/null || true
    sleep 0.4
    _is_pid_alive "$pid" && kill -9 "$pid" 2>/dev/null || true
  fi
}

_start_bg() {
  local project="$1" name="$2" cmd="$3" cwd="$4"
  local log="$LOG_DIR/${project}-${name}.log"
  (cd "$cwd" && nohup bash -lc "$cmd" >"$log" 2>&1 & echo $! )
}
