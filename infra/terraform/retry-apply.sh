#!/usr/bin/env bash
# Keep retrying `terraform apply` until Oracle has free Ampere capacity.
# Free A1 servers in busy regions often fail with "Out of host capacity";
# capacity frees up at random, so the fix is simply to try again.
#
# Usage:  TF_VAR_duckdns_token=... ./retry-apply.sh [interval_seconds] [max_hours]
set -uo pipefail
cd "$(dirname "$0")"

interval=${1:-120}
max_hours=${2:-12}
deadline=$(( $(date +%s) + max_hours * 3600 ))
attempt=0

while :; do
  attempt=$((attempt + 1))
  echo "[$(date '+%F %T')] attempt $attempt"
  out=$(terraform apply -input=false -no-color -auto-approve 2>&1)
  if [ $? -eq 0 ]; then
    echo "$out" | tail -12
    echo "[$(date '+%F %T')] SUCCESS after $attempt attempt(s)"
    exit 0
  fi
  if ! grep -q "Out of host capacity" <<<"$out"; then
    echo "$out" | grep -A3 "Error:" | head -30
    echo "[$(date '+%F %T')] FAILED with an error other than capacity; stopping."
    exit 1
  fi
  if [ "$(date +%s)" -ge "$deadline" ]; then
    echo "[$(date '+%F %T')] Still no capacity after ${max_hours}h; giving up."
    exit 2
  fi
  echo "  out of host capacity; retrying in ${interval}s"
  sleep "$interval"
done
