# backup schedule

Scheduling wires `aux4/cron` to the orchestrator. These tests run a dedicated cron
scheduler on a non-default port with a temporary working directory, so they never
touch a real scheduler. The fake provider (absolute path) lets the scheduled run
complete without a real database.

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
    if [ ! -f "$path" ]; then
      echo "artifact not found: $path" >&2
      exit 1
    fi
    bytes=$(wc -c <"$path" | tr -d ' ')
    printf '{"path":"%s","bytes":%s,"status":"success","action":"restore"}\n' "$path" "$bytes"
    ;;
  *)
    echo "unknown subcommand: $sub" >&2
    exit 1
    ;;
esac
```

```beforeAll
mkdir -p crondir artifacts
nohup aux4 cron start --port 8477 --dir "$PWD/crondir" >/dev/null 2>&1 &
sleep 2
```

```afterAll
aux4 cron stop --port 8477 >/dev/null 2>&1
rm -rf .local.db .jobs artifacts crondir
```

## schedule task creation

### should create a cron task named backup-<name> when registering with --schedule

```timeout
120000
```

```execute
aux4 backup register daily --command "sh $PWD/fake-provider.sh" --config dev --dir "$PWD/artifacts" --db "$PWD/.local.db" --jobsPath "$PWD/.jobs" --schedule "1 day" --port 8477 >/dev/null
aux4 cron list --port 8477 | jq -r '.[] | select(.name=="backup-daily") | "\(.name) every=\(.every) runsBackup=\(.run | startswith("aux4 backup run daily"))"'
```

```expect
backup-daily every=1 day runsBackup=true
```

### should remove the cron task on unschedule

```execute
aux4 backup unschedule daily --port 8477 >/dev/null
aux4 cron list --port 8477 | jq -r 'map(select(.name=="backup-daily")) | length'
```

```expect
0
```

## live scheduled run

### should fire a real backup run through the daemon

```timeout
40000
```

```execute
aux4 backup register fast --command "sh $PWD/fake-provider.sh" --config dev --dir "$PWD/artifacts" --db "$PWD/.local.db" --jobsPath "$PWD/.jobs" --schedule "5s" --max 1 --port 8477 >/dev/null
for i in $(seq 1 25); do c=$(aux4 repository find --db "$PWD/.local.db" --repository runs --expr "target='fast'" 2>/dev/null | jq 'length'); [ "$c" -ge 1 ] && break; sleep 1; done
for i in $(seq 1 20); do s=$(aux4 repository find --db "$PWD/.local.db" --repository runs --expr "target='fast'" 2>/dev/null | jq -r 'sort_by(.startedAt)|last|.status'); { [ "$s" = success ] || [ "$s" = failed ]; } && break; sleep 0.5; done
echo "runs=$c status=$s"
```

```expect
runs=1 status=success
```
