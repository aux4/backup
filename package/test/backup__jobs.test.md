# backup jobs

Inspecting the underlying `aux4/jobs` execution of a run: `logs` for a target's
latest run, and the `jobs` subprofile (`list`, `status`, `tail`, `logs`) keyed by
run id. Uses the same fake provider as the lifecycle test.

```file:fake-provider.sh
#!/bin/sh
sub="$1"
shift
path=""
while [ $# -gt 0 ]; do
  case "$1" in
    --path)
      path="$2"
      shift 2
      ;;
    --config | --configFile)
      shift 2
      ;;
    *)
      shift
      ;;
  esac
done
if [ -z "$path" ]; then
  echo "missing --path" >&2
  exit 1
fi
# a provider owns its artifact naming: append .sql when the path has no extension
case "$(basename "$path")" in
  *.*) ;;
  *) path="$path.sql" ;;
esac
case "$sub" in
  backup)
    printf 'FAKE BACKUP DATA %s\n' "$(date -u +%s)" >"$path"
    bytes=$(wc -c <"$path" | tr -d ' ')
    checksum=$(cksum "$path" | awk '{print $1}')
    printf '{"path":"%s","bytes":%s,"checksum":"%s","status":"success","format":"sql"}\n' "$path" "$bytes" "$checksum"
    ;;
  restore)
    bytes=$(wc -c <"$path" | tr -d ' ')
    printf '{"path":"%s","bytes":%s,"status":"success","action":"restore"}\n' "$path" "$bytes"
    ;;
  *)
    echo "unknown subcommand: $sub" >&2
    exit 1
    ;;
esac
```

```afterAll
rm -rf .local.db .jobs artifacts
```

## setup

### should register and run a backup to inspect

```timeout
120000
```

```execute
aux4 backup register jdb --command "sh fake-provider.sh" --config dev --dir ./artifacts --db .local.db >/dev/null
aux4 backup run jdb --db .local.db --jobsPath .jobs >/dev/null
for i in $(seq 1 30); do s=$(aux4 repository find --db .local.db --repository runs --expr "type='backup'" 2>/dev/null | jq -r 'sort_by(.startedAt)|last|.status'); { [ "$s" = success ] || [ "$s" = failed ]; } && break; sleep 0.3; done
aux4 repository find --db .local.db --repository runs --expr "type='backup'" | jq -r 'sort_by(.startedAt)|last|.status'
```

```expect
success
```

## logs

### should show status and stdout for the target's latest run

```execute
aux4 backup logs jdb --db .local.db --jobsPath .jobs
```

```expect:partial
# run jdb-**--- status ---**COMPLETED**--- stdout ---**"status":"success"
```

## jobs list

### should list the recorded jobs

```execute
aux4 backup jobs list --jobsPath .jobs
```

```expect:partial
"state":"COMPLETED"
```

## jobs status

### should show the job status for a run

```execute
RID=$(aux4 repository find --db .local.db --repository runs --expr "type='backup'" | jq -r 'sort_by(.startedAt)|last|.id')
aux4 backup jobs status "$RID" --db .local.db --jobsPath .jobs
```

```expect:partial
"state":"COMPLETED"
```

## jobs tail

### should tail a completed run's output

```execute
RID=$(aux4 repository find --db .local.db --repository runs --expr "type='backup'" | jq -r 'sort_by(.startedAt)|last|.id')
aux4 backup jobs tail "$RID" --db .local.db --jobsPath .jobs
```

```expect:partial
"status":"success"
```

## jobs logs

### should show status, stderr and stdout for a run

```execute
RID=$(aux4 repository find --db .local.db --repository runs --expr "type='backup'" | jq -r 'sort_by(.startedAt)|last|.id')
aux4 backup jobs logs "$RID" --db .local.db --jobsPath .jobs
```

```expect:partial
--- status ---**--- stderr ---**--- stdout ---
```

## missing job

### should fail when the run has no recorded job

```execute
aux4 backup jobs status ghost-run --db .local.db --jobsPath .jobs
```

```error:partial
Error: run 'ghost-run' has no job
```
