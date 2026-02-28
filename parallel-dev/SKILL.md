---
name: parallel-dev
description: Manage multiple development projects and repositories in parallel with isolated runtime ports, per-project start/stop workflows, and concurrent task execution. Use when handling multi-repo development, switching active projects, running multiple dev servers/tunnels simultaneously, or coordinating parallel implementation tasks with commit/push handoff discipline.
---

# Parallel Dev

Use this skill to run and coordinate multiple projects at the same time without port/process conflicts.

## Source of truth

Keep a registry JSON file (for example `~/workspace/ops/project-registry.json`) with all projects:

- project name (or alias, including Chinese names)
- local path
- repo URL
- ports (client/server)
- start/build/test commands
- optional tunnel command
- health URL

Do not hardcode per-project settings in scripts.

Support optional alias mapping (`aliases`) from short/human names to canonical project keys.

## Core workflow

1. Validate target project exists in registry.
2. Ensure ports are unique across running projects.
3. Start project runtime independently (server/client/tunnel).
4. Persist runtime state (PIDs, startedAt, URLs) in an active-state file.
5. Run project tasks in isolated working directory.
6. After each phase:
   - update README/HANDOFF
   - commit with clear message
   - push to main (or target branch)
7. Report concise status summary.

## Required scripts

Implement and use these scripts:

- `scripts/up.sh <project>`
  - start server/client/tunnel for one project
  - write pid/state
- `scripts/down.sh <project>`
  - stop only tracked PIDs for that project
- `scripts/status.sh`
  - list all project runtime states, ports, health, last commit
- `scripts/task.sh <project> "<task>"`
  - execute scoped task in project directory
  - run build/test when applicable
  - return changed files + commit hash
- `scripts/batch.sh <plan.json>`
  - dispatch multiple tasks in parallel across projects

## Safety rules

- Never kill untracked/unrelated processes.
- Never reuse occupied ports.
- On startup failure, rollback newly started processes.
- Keep repo boundaries strict: no cross-repo file edits.
- Prefer graceful stop (TERM), force kill only when needed.

## Parallel execution guidelines

- One project = one isolated runtime context.
- One task = one scoped execution context.
- Allow concurrent runs across different projects.
- Serialize conflicting operations within same repo/branch.
- Use clear progress checkpoints for long-running tasks.

## Handoff discipline

After each completed phase:

1. Update project docs (`README.md` and/or `HANDOFF.md`).
2. Commit with explicit message.
3. Push.
4. Record summary in status output:
   - project
   - branch
   - commit hash
   - URLs (local/public)
   - next recommended step

## Output format (every update)

- Project:
- Task:
- Status: (running / blocked / done)
- URLs:
- Commit:
- Notes:
