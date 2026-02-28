#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/common.sh"

project="${1:-}"
shift || true
task="${*:-}"
_require_project "$project"
[[ -n "$task" ]] || _die "usage: task.sh <project> \"<task command>\""

path="$(_project_field "$project" path 2>/dev/null || true)"
[[ -d "$path" ]] || _die "invalid project path: $path"

id="$(date +%s)-$RANDOM"
log="$LOG_DIR/task-${project}-${id}.log"
(
  cd "$path"
  echo "[parallel-dev] task start: $task"
  bash -lc "$task"
) >"$log" 2>&1

echo "[parallel-dev] task done: $project"
echo "- log: $log"
