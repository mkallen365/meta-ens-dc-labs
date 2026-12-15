#!/usr/bin/env bash
set -uo pipefail

INVENTORY="${1:-nodes.txt}"
STAMP="$(date '+%Y%m%d-%H%M%S')"
BACKUP_DIR="backups/$STAMP"
pass=0
fail=0

mkdir -p "$BACKUP_DIR"

while IFS= read -r node; do
  [[ -z "$node" ]] && continue
  container="clab-day1-fabric-${node}"
  outfile="$BACKUP_DIR/${node}.cfg"
  if docker exec "$container" vtysh -c "show running-config" > "$outfile" 2>/dev/null </dev/null && [[ -s "$outfile" ]]; then
    lines=$(wc -l < "$outfile")
    echo "PASS $node saved, $lines lines -> $outfile"
    pass=$((pass + 1))
  else
    echo "FAIL $node"
    rm -f "$outfile"
    fail=$((fail + 1))
  fi
done < "$INVENTORY"

echo "Summary: $pass backed up, $fail failed, in $BACKUP_DIR"
[[ "$fail" -eq 0 ]]
