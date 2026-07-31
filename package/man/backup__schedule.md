#### Description

The `schedule` command adds (or replaces) a cron task that runs a target's backup on a recurring schedule. It wires `aux4/cron` to the orchestrator: it registers a task named `backup-<name>` whose command is `aux4 backup run <name>` with the catalog `--db` and `--jobsPath` baked in as **absolute** paths, so scheduled runs always hit the same catalog regardless of the scheduler's working directory.

If a `backup-<name>` task already exists it is removed first, so `schedule` is idempotent (add-or-replace).

**The cron scheduler daemon must be running** on the given `--port` (start it with `aux4 cron start`). If it is not reachable, the command fails.

- **`--every`** accepts cron expressions like `30s`, `15 min`, `1 day`, `monday`.
- **`--at`** pins a time of day (`HH:MM`).
- **`--max`** auto-removes the task after N executions.

#### Usage

```bash
aux4 backup schedule <name> --every "<expr>" [--at HH:MM] [--max <N>] [--port <port>] [--db <file>] [--jobsPath <dir>]
```

--every     Cron schedule expression (e.g. `1 day`, `15 min`, `monday`, `30s`)
--at        Time of day (HH:MM)
--max       Max executions before the task auto-removes
--port      Cron scheduler port (default: `8421`)
--db        Catalog database file — resolved to absolute and baked into the scheduled run (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory — resolved to absolute and baked into the scheduled run (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 cron start
aux4 backup schedule mydb --every "1 day" --at 02:00
```

```text
Scheduled backup-mydb (every 1 day) on cron port 8421
```
