#### Description

The `backup` command is a backup **orchestrator** built entirely in `.aux4`. It never touches the backup bytes itself: it builds destination paths, runs a backup provider through `aux4/jobs`, and catalogs every target and run in `aux4/repository`.

It composes four building blocks:

- **`aux4/jobs`** — runs the provider asynchronously, captures its output, and fires an `--onComplete` hook that finalizes the run record.
- **`aux4/repository`** — the catalog, holding two repositories: `backups` (targets) and `runs` (executions).
- **`aux4/cron`** — optional scheduling of recurring backups via a `backup-<name>` cron task.
- **A backup provider** — any command that exposes `backup` and `restore` as sibling subcommands, accepts `--config`/`--configFile` and `--path`, owns its own I/O to that path, and prints a manifest JSON to stdout.

Subcommands:

- **apply** — converge targets from a declarative policy file (register new, update changed, deregister removed)
- **register** — register a backup target in the catalog (optionally schedule it)
- **deregister** — remove a target from the catalog (and optionally purge its runs)
- **targets** — list registered backup targets
- **run** — run a backup for a target, or `run all` for every target (`--wait` to block)
- **list** — list backup/restore runs (filter by `--target`/`--status`/`--limit`)
- **status** — per-target health: last success, age, last run state
- **restore** — restore from the latest successful backup, or a specific run
- **verify** — check a backup artifact still exists on disk with the recorded size
- **prune** — keep the last N successful artifacts, delete older ones (`prune all` for every target)
- **reconcile** — finalize stale `running` runs whose job has finished or died
- **logs** — show a run's job status, stderr, and stdout
- **jobs** — inspect the underlying jobs (list, status, tail, logs)
- **schedule** — add/replace a cron task that runs the backup on a schedule
- **unschedule** — remove the cron task for a target

#### Usage

```bash
aux4 backup <subcommand> [options]
```

#### Example

```bash
aux4 backup register mydb --command "aux4 db mysql" --config prod --dir /var/backups/mydb --retain 7
aux4 backup run mydb
aux4 backup list
```
