#### Description

The `jobs` command groups subcommands for inspecting the underlying `aux4/jobs` execution of backup and restore runs. Each subcommand maps a run id (from `aux4 backup list`) to its job and forwards to `aux4/jobs`.

Subcommands:

- **list** — list all backup/restore jobs
- **status** — show the job status for a run
- **tail** — tail a run's job output in real time
- **logs** — show status + stderr + stdout for a run's job

#### Usage

```bash
aux4 backup jobs <subcommand> [options]
```

#### Example

```bash
aux4 backup jobs list
aux4 backup jobs status mydb-20260718T120000Z
```
