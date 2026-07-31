#### Description

The `unschedule` command removes the cron task (`backup-<name>`) for a target from the running scheduler. The backup target itself remains registered in the catalog — only the schedule is removed.

**The cron scheduler daemon must be running** on the given `--port`.

#### Usage

```bash
aux4 backup unschedule <name> [--port <port>]
```

--port  Cron scheduler port (default: `8421`)

#### Example

```bash
aux4 backup unschedule mydb
```

```text
Unscheduled backup-mydb
```
