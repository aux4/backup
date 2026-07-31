#### Description

The `apply` command converges backup targets from a declarative policy file. Instead of registering targets one at a time with `register`, you define all your backup targets in a single YAML file and `apply` it — targets that are new get registered, targets that changed get updated, and targets that were removed from the file get deregistered.

The policy file uses the standard `config.yaml` format with a `config.targets` section:

```yaml
config:
  targets:
    prod-db:
      command: aux4 db postgres
      config: prod
      configFile: ./db.yaml
      dir: /var/backups/db
      schedule: 1 day
      at: "02:00"
      retain: 30
    app-files:
      command: aux4 files
      dir: /var/backups/app
      retain: 7
```

Each key under `targets` is the target name. The values are the same fields accepted by `register`: `command`, `config`, `configFile`, `dir`, `retain`, `schedule`, `at`.

**Convergence behavior:**

- **New targets** (in the file but not in the catalog) are registered, optionally with their schedule.
- **Unchanged targets** (same command, config, destination, retain) are left untouched and reported as "(unchanged)".
- **Changed targets** (any field differs) are deregistered and re-registered with the new values.
- **Removed targets** (in the catalog but not in the file) are deregistered. Their run history is preserved — use `deregister --purge` manually if you want to delete it.

The file is the source of truth. Run `apply` after editing the policy to converge to the desired state.

#### Usage

```bash
aux4 backup apply <policy-file> [--db <file>] [--jobsPath <dir>] [--port <port>]
```

--db        Catalog database file (default: `~/.aux4.config/backup/catalog.db`)
--jobsPath  Jobs storage directory (default: `~/.aux4.config/backup/jobs`)
--port      Cron scheduler port (default: 8421)

#### Example

```bash
aux4 backup apply backup-policy.yaml
```

```text
Registered backup target 'prod-db' -> /var/backups/db
app-files (unchanged)
Deregistered backup target 'old-target'
```
