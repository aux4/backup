#!/bin/sh
# Fake backup provider for aux4/backup tests.
# Implements the provider contract: `backup --path X` and `restore --path X`.
# Accepts and ignores --config / --configFile. Prints a manifest JSON to stdout.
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
