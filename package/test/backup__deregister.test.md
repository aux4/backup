# backup deregister

Removing a target from the catalog, optionally purging its runs and artifacts.
Uses the same fake provider as the lifecycle test.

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

## deregister

### should remove the named target

```timeout
120000
```

```execute
aux4 backup register keep --command "sh fake-provider.sh" --config dev --dir ./artifacts --db .local.db >/dev/null
aux4 backup register drop --command "sh fake-provider.sh" --config dev --dir ./artifacts --db .local.db >/dev/null
aux4 backup deregister drop --db .local.db
```

```expect
Deregistered backup target 'drop'
```

### should leave the other target registered

```timeout
120000
```

```execute
aux4 backup targets --db .local.db | jq -r '[.[].id] | join(",")'
```

```expect
keep
```

## deregister --purge

### should delete the target's runs and artifacts

```timeout
120000
```

```execute
aux4 backup register purgeme --command "sh fake-provider.sh" --config dev --dir ./artifacts --db .local.db >/dev/null
aux4 backup run purgeme --db .local.db --jobsPath .jobs >/dev/null
for i in $(seq 1 30); do s=$(aux4 repository find --db .local.db --repository runs --expr "target='purgeme'" 2>/dev/null | jq -r 'sort_by(.startedAt)|last|.status'); { [ "$s" = success ] || [ "$s" = failed ]; } && break; sleep 0.3; done
runsBefore=$(aux4 repository find --db .local.db --repository runs --expr "target='purgeme'" | jq 'length')
artBefore=$(ls artifacts/purgeme-*.sql 2>/dev/null | wc -l | tr -d ' ')
aux4 backup deregister purgeme --purge true --db .local.db >/dev/null
runsAfter=$(aux4 repository find --db .local.db --repository runs --expr "target='purgeme'" | jq 'length')
artAfter=$(ls artifacts/purgeme-*.sql 2>/dev/null | wc -l | tr -d ' ')
echo "before runs=$runsBefore art=$artBefore / after runs=$runsAfter art=$artAfter"
```

```expect
before runs=1 art=1 / after runs=0 art=0
```

## missing target

### should fail when deregistering an unknown target

```execute
aux4 backup deregister nope --db .local.db
```

```error:partial
Error: no backup target 'nope' registered
```
