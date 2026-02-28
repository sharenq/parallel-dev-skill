# parallel-dev-skill

OpenClaw skill package for parallel multi-project development workflows.

## Included

- `parallel-dev/SKILL.md`
- `parallel-dev/references/registry.schema.md`
- `parallel-dev/scripts/common.sh`
- `parallel-dev/scripts/up.sh`
- `parallel-dev/scripts/down.sh`
- `parallel-dev/scripts/status.sh`
- `parallel-dev/scripts/task.sh`
- `parallel-dev/scripts/batch.sh`

## Runtime defaults

- Registry path: `~/workspace/ops/project-registry.json`
- State/log path: `~/.parallel-dev/`

Override via env:

- `PARALLEL_DEV_REGISTRY`
- `PARALLEL_DEV_HOME`

## Alias support

Registry supports optional `aliases` so you can use short names or Chinese names, e.g. `你畫我猜 -> sketchsprint`.
