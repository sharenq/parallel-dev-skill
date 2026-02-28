#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/common.sh"

project_input="${1:-}"
shift || true
task="${*:-}"
project="$(_resolve_project "$project_input")"
[[ -n "$task" ]] || _die "usage: task.sh <project-or-alias> \"<task command>\""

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
[[ "$project_input" != "$project" ]] && echo "- alias: $project_input -> $project"
echo "- log: $log"
