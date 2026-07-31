#### Description

The `register` command records a backup target in the catalog (`backups` repository). A target names a provider command, the config it should run with, and the local base directory where artifacts are written. Later, `aux4 backup run <name>` looks up this record to build and execute the backup.

The `--command` value is a provider command **prefix** that exposes `backup` and `restore` as sibling subcommands. The orchestrator appends ` backup --config <cfg> [--configFile <f>] --path <path>` (or ` restore ...`) when it runs the provider — connection details come from the provider's config, keeping secrets out of the catalog.

The catalog record stores: `{ command, config, configFile, destination, retain, schedule, at, createdAt }`. `destination` is the local base directory (`--dir`); v1 supports local destinations only.

If `--schedule` is given, `register` also creates a cron task `backup-<name>` (via `aux4 backup schedule`) that runs `aux4 backup run <name>` on the schedule, baking in the same `--db`/`--jobsPath`. This requires the cron scheduler daemon to be running on `--port`; if it is not reachable, registration still succeeds and a warning is printed.

#### Usage

```bash
aux4 backup register <name> --command "<provider>" [--config <cfg>] [--configFile <f>] --dir <local-base> [--retain <N>] [--schedule "<expr>"] [--at HH:MM] [--max <N>] [--port <port>] [--db <file>] [--jobsPath <dir>]
```

--command     Provider command prefix exposing `backup`/`restore` subcommands (e.g. `aux4 db mysql`)
--config      Provider config profile passed to the provider as `--config`
--configFile  Provider config file passed to the provider as `--configFile`
--dir         Local destination base directory for artifacts
--retain      Number of successful artifacts to keep when pruning (default: `7`)
--schedule    Optional cron schedule expression; when set, creates a `backup-<name>` cron task
--at          Optional time of day (HH:MM) for the schedule
--max         Optional max scheduled executions before the cron task auto-removes
--port        Cron scheduler port (default: `8421`)
--db          Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath    Jobs storage directory, baked into the scheduled run (default: `~/.aux4.config/backup/jobs`)

#### Example

```bash
aux4 backup register mydb \
  --command "aux4 db mysql" \
  --config prod \
  --configFile ./db.yaml \
  --dir /var/backups/mydb \
  --retain 7
```

```text
Registered backup target 'mydb' -> /var/backups/mydb
```

Register with a daily schedule (requires `aux4 cron start`):

```bash
aux4 backup register mydb --command "aux4 db mysql" --config prod --dir /var/backups/mydb --schedule "1 day" --at 02:00
```
