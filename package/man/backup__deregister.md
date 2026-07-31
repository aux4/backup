#### Description

The `deregister` command removes a backup target from the catalog and deletes its cron schedule (best-effort — an unreachable scheduler is ignored). By default the target's existing run records and artifacts are left in place.

With `--purge`, every `runs` record belonging to the target is deleted along with its artifact file on disk.

#### Usage

```bash
aux4 backup deregister <name> [--purge <true>] [--port <port>] [--db <file>]
```

--purge  Also delete this target's run records and their artifacts on disk (default: off)
--port   Cron scheduler port used to remove the schedule (default: 8421)
--db     Catalog database file (default: `~/.aux4.config/backup/catalog.db`)

#### Example

```bash
aux4 backup deregister mydb --purge true
```

```text
Purged run mydb-20260718T120000Z
Deregistered backup target 'mydb'
```
