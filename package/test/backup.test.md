# backup

End-to-end lifecycle of the backup orchestrator using a fake provider. The fake
provider implements the provider contract (`backup --path X` / `restore --path X`),
writing a small file and printing a manifest, so the loop can be exercised without
a real database.

```file:fake-provider.sh
#!/bin/sh
sub="$1"
shift
path=""
config=""
while [ $# -gt 0 ]; do
  case "$1" in
    --path)
      path="$2"
      shift 2
      ;;
    --config)
      config="$2"
      shift 2
      ;;
    --configFile)
      shift 2
      ;;
    *)
      shift
      ;;
  esac
done
printf '%s config=%s\n' "$sub" "$config" >>provider-calls.log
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

```afterAll
rm -rf .local.db .jobs artifacts provider-calls.log
```

## register

### should register a backup target

```timeout
120000
```

```execute
aux4 backup register mydb --command "sh fake-provider.sh" --config dev --dir ./artifacts --retain 2 --db .local.db
```

```expect
Registered backup target 'mydb' -> ./artifacts
```

## targets

### should list the registered target as json

```execute
aux4 backup targets --db .local.db
```

```expect:partial
"id":"mydb"*"config":"dev"*"retain":2
```

## run

### should run a backup and finalize the run record as success

```timeout
120000
```

```execute
aux4 backup run mydb --db .local.db --jobsPath .jobs >/dev/null
for i in $(seq 1 30); do s=$(aux4 repository find --db .local.db --repository runs --expr "type='backup'" 2>/dev/null | jq -r 'sort_by(.startedAt)|last|.status'); { [ "$s" = success ] || [ "$s" = failed ]; } && break; sleep 0.3; done
aux4 repository find --db .local.db --repository runs --expr "type='backup'" | jq -r 'sort_by(.startedAt)|last | "status=\(.status) hasPath=\(.path!=null and .path!="") hasChecksum=\(.checksum!=null)"'
```

```expect
status=success hasPath=true hasChecksum=true
```

### should write the artifact to disk

```execute
ls artifacts | wc -l | tr -d ' '
```

```expect
1
```

## list

### should list the run as json

```execute
aux4 backup list --db .local.db
```

```expect:partial
"id":"mydb-*"type":"backup"*"status":"success"
```

## restore

### should restore from the latest successful backup

```timeout
120000
```

```execute
aux4 backup restore mydb --db .local.db --jobsPath .jobs >/dev/null
for i in $(seq 1 30); do s=$(aux4 repository find --db .local.db --repository runs --expr "type='restore'" 2>/dev/null | jq -r 'sort_by(.startedAt)|last|.status'); { [ "$s" = success ] || [ "$s" = failed ]; } && break; sleep 0.3; done
aux4 repository find --db .local.db --repository runs --expr "type='restore'" | jq -r 'sort_by(.startedAt)|last | "status=\(.status) type=\(.type)"'
```

```expect
status=success type=restore
```

## prune

### should keep the last N successful backups and delete older artifacts

```timeout
120000
```

```execute
aux4 backup run mydb --db .local.db --jobsPath .jobs >/dev/null
sleep 1.2
aux4 backup run mydb --db .local.db --jobsPath .jobs >/dev/null
for i in $(seq 1 30); do c=$(aux4 repository find --db .local.db --repository runs --expr "type='backup' and status='success'" 2>/dev/null | jq 'length'); [ "$c" -ge 3 ] && break; sleep 0.3; done
aux4 backup prune mydb --db .local.db >/dev/null
aux4 repository find --db .local.db --repository runs --expr "type='backup'" | jq 'length'
```

```expect
2
```

### should leave exactly retain artifacts on disk

```execute
ls artifacts | wc -l | tr -d ' '
```

```expect
2
```

## restore variants

### should restore a specific run with --at

```timeout
120000
```

```execute
OLD=$(aux4 repository find --db .local.db --repository runs --expr "type='backup' and status='success'" | jq -r 'sort_by(.startedAt)|first|.id')
WANT=$(aux4 repository read --db .local.db --repository runs --id "$OLD" | jq -r '.[0].path')
before=$(aux4 repository find --db .local.db --repository runs --expr "type='restore'" | jq 'length')
aux4 backup restore mydb --at "$OLD" --db .local.db --jobsPath .jobs >/dev/null
for i in $(seq 1 30); do c=$(aux4 repository find --db .local.db --repository runs --expr "type='restore'" 2>/dev/null | jq 'length'); [ "$c" -gt "$before" ] && break; sleep 0.3; done
GOT=$(aux4 repository find --db .local.db --repository runs --expr "type='restore'" | jq -r 'sort_by(.startedAt)|last|.path')
[ "$WANT" = "$GOT" ] && echo "restored from specified run" || echo "mismatch want=$WANT got=$GOT"
```

```expect
restored from specified run
```

### should forward a config override with --config

```timeout
120000
```

```execute
aux4 backup restore mydb --config staging --db .local.db --jobsPath .jobs >/dev/null
for i in $(seq 1 30); do grep -q 'restore config=staging' provider-calls.log 2>/dev/null && break; sleep 0.3; done
grep -q 'restore config=staging' provider-calls.log && echo "forwarded staging" || echo "not forwarded"
```

```expect
forwarded staging
```

## missing target

### should fail when the target is not registered

```execute
aux4 backup run ghost --db .local.db --jobsPath .jobs
```

```error:partial
Error: no backup target 'ghost' registered
```
