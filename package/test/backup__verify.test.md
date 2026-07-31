# backup verify

Verifying that a backup artifact still exists on disk with the recorded size.
Uses the same fake provider as the lifecycle test and `run --wait` to make the
backup synchronous.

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

## verify

### should report ok when the artifact exists with the recorded size

```timeout
120000
```

```execute
aux4 backup register vdb --command "sh fake-provider.sh" --config dev --dir ./artifacts --db .local.db >/dev/null
aux4 backup run vdb --wait true --db .local.db --jobsPath .jobs >/dev/null
aux4 backup verify vdb --db .local.db
```

```expect:partial
ok vdb-
```

### should report SIZE MISMATCH when the artifact changed

```timeout
120000
```

```execute
F=$(ls artifacts/vdb-*.sql | head -1)
echo "corrupted-to-a-different-size" > "$F"
aux4 backup verify vdb --db .local.db
```

```error:partial
SIZE MISMATCH
```

### should report MISSING when the artifact is gone

```timeout
120000
```

```execute
F=$(ls artifacts/vdb-*.sql | head -1)
rm -f "$F"
aux4 backup verify vdb --db .local.db
```

```error:partial
MISSING
```
