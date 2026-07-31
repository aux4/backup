#### Description

The `restore` command restores a target from a previously captured artifact. By default it selects the target's latest successful backup run; pass `--at <runId>` to restore from a specific run.

It reads the selected run's artifact path, writes a `restore`-type `runs` record with `status: running`, and enqueues the provider's `restore` subcommand as a background job (with an `--onComplete` hook that finalizes the record, just like `run`).

Use `--config` to override the provider config profile for the restore — for example, restoring a production backup into a staging database.

#### Usage

```bash
aux4 backup restore <name> [--at <runId>] [--config <override>] [--db <file>] [--jobsPath <dir>]
```

--at        Specific run id to restore from (default: latest successful backup)
--config    Override provider config profile for the restore (default: the target's registered config)
--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)

#### Example

Restore the latest successful backup:

```bash
aux4 backup restore mydb
```

```text
Started restore run mydb-restore-20260720T130000Z from /var/backups/mydb/mydb-20260720T120000Z.sql
```

Restore a specific run into a staging database:

```bash
aux4 backup restore mydb --at mydb-20260720T120000Z --config staging
```
