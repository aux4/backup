# backup status

Per-target health overview: a target with a successful backup versus one with no
runs yet.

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

## status

### should report last success, age, backup count and schedule per target

```timeout
120000
```

```execute
aux4 backup register s1 --command "sh fake-provider.sh" --config dev --dir ./artifacts --schedule '1 day' --db .local.db >/dev/null
aux4 backup register s2 --command "sh fake-provider.sh" --config dev --dir ./artifacts --db .local.db >/dev/null
aux4 backup run s1 --wait true --db .local.db --jobsPath .jobs >/dev/null
aux4 backup status --db .local.db | jq -c '[.[] | {target, hasSuccess: (.lastSuccess != "never"), lastRun, backups, hasSchedule: (.schedule != "" and .schedule != "-")}] | sort_by(.target)'
```

```expect
[{"target":"s1","hasSuccess":true,"lastRun":"success","backups":1,"hasSchedule":true},{"target":"s2","hasSuccess":false,"lastRun":"none","backups":0,"hasSchedule":false}]
```
