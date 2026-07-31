# backup reconcile

Finalizing stale `running` runs: one whose job actually completed (its
`onComplete` never fired), and an orphan whose job does not exist.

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
  *)
    echo "unknown subcommand: $sub" >&2
    exit 1
    ;;
esac
```

```afterAll
rm -rf .local.db .jobs artifacts
```

## reconcile

### should finalize a stale running run whose job completed

```timeout
120000
```

```execute
aux4 backup register r1 --command "sh fake-provider.sh" --config dev --dir ./artifacts --db .local.db >/dev/null
aux4 backup run r1 --wait true --db .local.db --jobsPath .jobs >/dev/null
RID=$(aux4 backup list --target r1 --db .local.db | jq -r '.[0].id')
aux4 repository read --db .local.db --repository runs --id "$RID" | jq -c '.[0] | del(.id) | .status="running" | del(.exitCode) | .bytes=null | .checksum=null' | aux4 repository write --db .local.db --repository runs --id "$RID" >/dev/null
aux4 backup reconcile --db .local.db --jobsPath .jobs >/dev/null
aux4 repository read --db .local.db --repository runs --id "$RID" | jq -r '.[0] | "\(.status) bytes=\(.bytes != null) exit=\(.exitCode)"'
```

```expect
success bytes=true exit=0
```

### should mark an orphan running run as failed

```timeout
120000
```

```execute
echo '{"target":"r1","type":"backup","status":"running","path":"./artifacts/nope.sql","startedAt":"2026-01-01T00:00:00Z"}' | aux4 repository write --db .local.db --repository runs --id orphan >/dev/null
aux4 backup reconcile --db .local.db --jobsPath .jobs >/dev/null
aux4 repository read --db .local.db --repository runs --id orphan | jq -r '.[0].status'
```

```expect
failed
```
