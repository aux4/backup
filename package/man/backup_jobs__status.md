#### Description

Shows the `aux4/jobs` status for a run. The run id (from `aux4 backup list`) is resolved to its `jobId` in the catalog, then queried. Fails if the run has no recorded job.

#### Usage

```bash
aux4 backup jobs status <run> [--db <file>] [--jobsPath <dir>]
```

--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 backup jobs status mydb-20260718T120000Z
```
