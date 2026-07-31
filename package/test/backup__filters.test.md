# backup run --wait, list filters, prune all

Synchronous runs (`--wait`), filtering `list`, and pruning every target at once.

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

## run --wait

### should block and report the final status

```timeout
120000
```

```execute
aux4 backup register f1 --command "sh fake-provider.sh" --config dev --dir ./artifacts --retain 2 --db .local.db >/dev/null
aux4 backup run f1 --wait true --db .local.db --jobsPath .jobs
```

```expect:partial
Run f1-**finished: success
```

## list filters

### should filter runs by target

```timeout
120000
```

```execute
aux4 backup register f2 --command "sh fake-provider.sh" --config dev --dir ./artifacts --retain 2 --db .local.db >/dev/null
aux4 backup run f2 --wait true --db .local.db --jobsPath .jobs >/dev/null
aux4 backup list --target f1 --db .local.db | jq -r '[.[].id] | map(startswith("f1")) | all'
```

```expect
true
```

### should filter runs by status and limit the count

```timeout
120000
```

```execute
aux4 backup list --status success --limit 1 --db .local.db | jq 'length'
```

```expect
1
```

## prune all

### should prune every target to its retain value

```timeout
120000
```

```execute
sleep 1.2
aux4 backup run f1 --wait true --db .local.db --jobsPath .jobs >/dev/null
sleep 1.2
aux4 backup run f1 --wait true --db .local.db --jobsPath .jobs >/dev/null
aux4 backup prune all --db .local.db >/dev/null
aux4 backup list --target f1 --status success --db .local.db | jq 'length'
```

```expect
2
```
