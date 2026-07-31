# backup apply

Converge backup targets from a declarative policy file. The policy is a YAML
file with a `config.targets` section — each key is a target name and its value
is the registration parameters. `apply` registers what is defined, updates
what changed, and deregisters anything not in the policy.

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
case "$(basename "$path")" in
  *.*) ;;
  *) path="$path.sql" ;;
esac
case "$sub" in
  backup)
    printf 'FAKE BACKUP DATA\n' >"$path"
    bytes=$(wc -c <"$path" | tr -d ' ')
    printf '{"path":"%s","bytes":%s,"status":"success","format":"sql"}\n' "$path" "$bytes"
    ;;
  restore)
    printf '{"path":"%s","status":"success","action":"restore"}\n' "$path"
    ;;
esac
```

```afterAll
rm -rf .local.db .jobs artifacts
```

## apply registers targets from a policy file

```file:policy.yaml
config:
  targets:
    alpha:
      command: sh fake-provider.sh
      config: dev
      dir: ./artifacts
      retain: 5
    beta:
      command: sh fake-provider.sh
      config: dev
      dir: ./artifacts
      retain: 3
```

### should register all targets from the policy

```timeout
120000
```

```execute
aux4 backup apply policy.yaml --db .local.db --jobsPath .jobs
```

```expect:partial
Registered**alpha**Registered**beta
```

### should report unchanged on re-apply

```timeout
120000
```

```execute
aux4 backup apply policy.yaml --db .local.db --jobsPath .jobs
```

```expect:partial
alpha (unchanged)**beta (unchanged)
```

## apply updates changed targets

```file:policy-updated.yaml
config:
  targets:
    alpha:
      command: sh fake-provider.sh
      config: dev
      dir: ./artifacts
      retain: 10
    beta:
      command: sh fake-provider.sh
      config: dev
      dir: ./artifacts
      retain: 3
```

### should re-register the changed target and leave the other unchanged

```timeout
120000
```

```execute
aux4 backup apply policy-updated.yaml --db .local.db --jobsPath .jobs
```

```expect:partial
Registered**alpha**beta (unchanged)
```

### should have the new retain value

```execute
aux4 repository read --db .local.db --repository backups --id alpha | jq -r '.[0].retain'
```

```expect
10
```

## apply deregisters removed targets

```file:policy-reduced.yaml
config:
  targets:
    alpha:
      command: sh fake-provider.sh
      config: dev
      dir: ./artifacts
      retain: 10
```

### should deregister the target removed from the policy

```timeout
120000
```

```execute
aux4 backup apply policy-reduced.yaml --db .local.db --jobsPath .jobs
```

```expect:partial
alpha (unchanged)**Deregistered**beta
```

### should leave only the remaining target

```execute
aux4 backup targets --db .local.db | jq -r '[.[].id] | join(",")'
```

```expect
alpha
```
