#### Description

The `reconcile` command finalizes stale `running` run records. A run is written `running` at start and finalized by the job's `onComplete` hook — but if that hook never fires (the job's monitor was killed, the host rebooted, the scheduler was down), the record stays `running` forever and clutters `list`/`status`.

`reconcile` scans every `running` run, finds its job in `aux4/jobs` (matched by the job's `onComplete`, which carries the run id), and:

- **job still genuinely running** (state RUNNING and its process alive) → left untouched
- **job finished** → finalized to `success`/`failed` from the job's exit code, pulling `bytes`/`checksum` from the provider manifest
- **job gone or dead** → marked `failed`

Run it after a crash or on a schedule to keep the catalog honest.

#### Usage

```bash
aux4 backup reconcile [--db <file>] [--jobsPath <dir>]
```

--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 backup reconcile
```

```text
Reconciled mydb-20260728T020000Z -> success
Reconciled logsdb-20260728T020500Z -> failed
```
