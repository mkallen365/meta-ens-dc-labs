#!/usr/bin/env bash
set -uo pipefail

INVENTORY="${1:-nodes.txt}"
LOG="health-$(date '+%Y%m%d-%H%M%S').log"
pass=0
fail=0

log() {
  echo "$(date '+%F %T') $*" | tee -a "$LOG"
}

while IFS= read -r node; do
  [[ -z "$node" ]] && continue
  container="clab-day1-fabric-${node}"
  if [[ "$(docker inspect -f '{{.State.Running}}' "$container" 2>/dev/null)" == "true" ]]; then
    log "PASS $node container running"
    pass=$((pass + 1))
  else
    log "FAIL $node container not running or missing"
    fail=$((fail + 1))
  fi
done < "$INVENTORY"

if docker exec clab-day1-fabric-leaf1 ping -I 10.10.10.1 -c 3 -q 10.10.10.2 >/dev/null 2>&1; then
  log "PASS leaf1 -> leaf2 loopback ping"
  pass=$((pass + 1))
else
  log "FAIL leaf1 -> leaf2 loopback ping"
  fail=$((fail + 1))
fi

log "Summary: $pass passed, $fail failed"
[[ "$fail" -eq 0 ]]
