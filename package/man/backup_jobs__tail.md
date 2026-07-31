#### Description

Tails a run's job output in real time (from `aux4/jobs`). The run id is resolved to its `jobId` before tailing. Fails if the run has no recorded job.

#### Usage

```bash
aux4 backup jobs tail <run> [--db <file>] [--jobsPath <dir>]
```

--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 backup jobs tail mydb-20260718T120000Z
```
