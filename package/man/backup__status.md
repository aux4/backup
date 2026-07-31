#### Description

The `status` command shows a per-target health summary: for each registered target, its most recent successful backup, how many hours ago that was (`ageHours`), and the state of its most recent run. It's the at-a-glance view for answering "am I actually covered, and is anything stale?".

`lastSuccess` is `never` and `ageHours` is null when a target has no successful backup yet. By default it prints JSON; on a TTY it renders as a table.

#### Usage

```bash
aux4 backup status [--db <file>]
```

--db  Catalog database file (default: `~/.aux4.config/backup/catalog.db`)

#### Example

```bash
aux4 backup status
```

```text
target  lastSuccess           ageHours  lastRun
mydb    2026-07-28T02:00:00Z  6         success
logsdb  never                 -         failed
```
