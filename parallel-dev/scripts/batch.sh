#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/common.sh"

plan="${1:-}"
[[ -f "$plan" ]] || _die "usage: batch.sh <plan.json>"

python3 - "$plan" <<'PY' >"$TASK_STATE_DIR/.batch.tmp"
import json,sys
items=json.load(open(sys.argv[1]))
for it in items:
    print(f"{it['project']}\t{it['task']}")
PY

pids=()
while IFS=$'\t' read -r project task; do
  [[ -z "$project" ]] && continue
  "$DIR/task.sh" "$project" "$task" &
  pids+=("$!")
done <"$TASK_STATE_DIR/.batch.tmp"

fail=0
for p in "${pids[@]}"; do
  wait "$p" || fail=1
done
rm -f "$TASK_STATE_DIR/.batch.tmp"

[[ "$fail" -eq 0 ]] && echo "[parallel-dev] batch done" || _die "batch finished with failures"
