#### Description

The `list` command prints the backup and restore runs from the catalog, newest first — run id, type (`backup` or `restore`), status (`running`, `success` or `failed`), size in bytes, and start time. By default it prints JSON; on a TTY it renders as a table.

Because run records are written at start with `status: running`, in-flight and crashed/orphaned runs remain visible here until finalized (see `aux4 backup reconcile`). Use `aux4 backup targets` to see the registered targets instead of runs.

Filter with `--target`, `--status`, and `--limit`.

#### Usage

```bash
aux4 backup list [--target <name>] [--status <status>] [--limit <N>] [--db <file>]
```

--target  Only show runs for this target
--status  Only show runs with this status (`running`, `success`, `failed`)
--limit   Maximum number of runs to return (newest first)
--db      Catalog database file (default: `~/.aux4.config/backup/catalog.db`)

#### Example

```bash
aux4 backup list --target mydb --status success --limit 5
```

```text
id                     type    status   bytes  startedAt
mydb-20260728T020000Z  backup  success  1982   Jul 28, 2026, 02:00 AM
```
