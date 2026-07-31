#### Description

The `targets` command lists every registered backup target from the catalog's `backups` repository. By default it prints JSON; on a TTY it renders as a table.

Each row shows the target name (`id`), its provider `command`, `config` profile, absolute `destination` directory, `retain` count, and `schedule` (if the target was registered with one).

Use `aux4 backup list` to see the *runs*; `targets` shows the registered *targets*.

#### Usage

```bash
aux4 backup targets [--db <file>]
```

--db  Catalog database file (default: `~/.aux4.config/backup/catalog.db`)

#### Example

```bash
aux4 backup targets
```

```text
id    command        config  destination        retain  schedule
mydb  aux4 db mysql  prod    /var/backups/mydb   7       1 day
```
