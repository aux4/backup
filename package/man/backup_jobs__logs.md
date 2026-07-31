#### Description

Shows the job status, stderr, and stdout for a run's job in one shot. Equivalent to `aux4 backup logs --run <run>`, but keyed directly by run id. Fails if the run has no recorded job.

#### Usage

```bash
aux4 backup jobs logs <run> [--db <file>] [--jobsPath <dir>]
```

--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 backup jobs logs mydb-20260718T120000Z
```
