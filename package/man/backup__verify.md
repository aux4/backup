#### Description

The `verify` command checks that a backup artifact still exists on disk with the size that was recorded when it was created. It resolves the target's latest successful backup (or the run named by `--at`), then confirms the artifact file is present and its byte count matches the recorded `bytes`.

It fails with `MISSING` if the file is gone, or `SIZE MISMATCH` if the size differs. Checksum re-verification is not performed here, because the checksum algorithm is the provider's — `verify` is provider-agnostic and checks presence and size only.

#### Usage

```bash
aux4 backup verify <name> [--at <runId>] [--db <file>]
```

--at  Specific run id to verify (default: the target's latest successful backup)
--db  Catalog database file (default: `~/.aux4.config/backup/catalog.db`)

#### Example

```bash
aux4 backup verify mydb
```

```text
ok mydb-20260728T020000Z: /var/backups/mydb/mydb-20260728T020000Z.sql (1982 bytes)
```
