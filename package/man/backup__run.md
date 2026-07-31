#### Description

The `run` command runs a backup for a registered target. Pass a target name to back up one target, or `all` to run every registered target.

For a single target it:

1. Builds a run id (`<name>-<timestamp>`) and artifact path (`<destination>/<name>-<timestamp>.sql`).
2. Writes a `runs` record with `status: running` — so in-flight and crashed runs are visible in `list` immediately.
3. Enqueues the provider's `backup` subcommand as a background job via `aux4/jobs`, passing `--config`, `--configFile` (if set) and `--path`.
4. Registers an `--onComplete` hook that finalizes the run record with `status` (from the job exit code), `bytes`, `checksum`, `exitCode`, `jobId` and `finishedAt` — parsed from the provider's manifest (last line of the job's stdout).

`run` returns as soon as the job is enqueued; the backup completes asynchronously. Use `aux4 backup list` to see the final status, or pass `--wait` to block until the run finishes and report its final status (useful in CI).

#### Usage

```bash
aux4 backup run <name> [--wait true] [--db <file>] [--jobsPath <dir>]
aux4 backup run all [--wait true] [--db <file>] [--jobsPath <dir>]
```

--wait      Block until the run finishes and report its final status (default: async)
--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 backup run mydb
```

```text
Started backup run mydb-20260720T120000Z (/var/backups/mydb/mydb-20260720T120000Z.sql)
```

Block until it finishes:

```bash
aux4 backup run mydb --wait true
```

```text
Started backup run mydb-20260720T120000Z (/var/backups/mydb/mydb-20260720T120000Z.sql)
Run mydb-20260720T120000Z finished: success
```

Run every registered target:

```bash
aux4 backup run all
```
