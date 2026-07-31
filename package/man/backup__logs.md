#### Description

The `logs` command shows the job execution detail for a run — its status, stderr, and stdout — by resolving the run's `jobId` from the catalog and reading it from `aux4/jobs`.

By default it targets the latest run for `<name>`; pass `--run <runId>` to inspect a specific run.

#### Usage

```bash
aux4 backup logs <name> [--run <runId>] [--db <file>] [--jobsPath <dir>]
```

--run       Specific run id (default: the target's latest run)
--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 backup logs mydb
```

```text
# run mydb-20260718T120000Z (job 42)
--- status ---
{"id":"42","state":"COMPLETED","exitCode":0}
--- stderr ---
--- stdout ---
{"path":"/var/backups/mydb/mydb-20260718T120000Z.sql","bytes":1982,"status":"success"}
```
