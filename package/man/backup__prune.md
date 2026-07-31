#### Description

The `prune` command enforces retention over a target's local artifacts. It keeps the last N successful backups (newest first) and deletes the older ones — removing both the artifact file from disk and its `runs` record from the catalog. Pass `all` to prune every registered target.

When `--retain` is omitted, the target's registered `retain` value is used (falling back to `7` if the target has none).

Only successful `backup` runs are considered for retention; `restore` runs and failed runs are left untouched.

#### Usage

```bash
aux4 backup prune <name> [--retain <N>] [--db <file>]
aux4 backup prune all [--retain <N>] [--db <file>]
```

--retain  Number of successful backups to keep (default: the target's registered retain value)
--db      Catalog database file (default: `~/.aux4.config/backup/catalog.db`)

#### Example

```bash
aux4 backup prune mydb --retain 3
```

```text
Pruned mydb-20260718T120000Z
Pruned mydb-20260717T120000Z
```

Prune every target to its registered retain value:

```bash
aux4 backup prune all
```
