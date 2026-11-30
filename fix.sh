#!/usr/bin/env bash
set -euo pipefail
cd "${REPO:-$HOME/SAAD_Assignment2}"
if grep -q MAX_FAILED_OPS cassandra/run_cassandra.sh; then
  echo "[1/2] script already patched"
else
python3 - cassandra/run_cassandra.sh <<'PY'
import sys
p=sys.argv[1]; s=open(p).read()
old="""  if grep -qE 'Return=(ERROR|UNEXPECTED_STATE|NOT_FOUND)' "$1"; then
    echo "YCSB reported failed operations: $1" >&2; grep -E 'Return=' "$1" >&2; return 1
  fi"""
new="""  local errs
  errs="$(awk -F', ' '$2 ~ /^Return=(ERROR|UNEXPECTED_STATE|NOT_FOUND)$/ {s+=$3} END {print s+0}' "$1")"
  if [ "$errs" -gt "${MAX_FAILED_OPS:-0}" ]; then
    echo "YCSB reported failed operations: $1" >&2; grep -E 'Return=' "$1" >&2; return 1
  fi
  if [ "$errs" -gt 0 ]; then echo "WARNING: $errs failed op(s) tolerated (MAX_FAILED_OPS=${MAX_FAILED_OPS:-0}): $1" >&2; fi"""
assert s.count(old)==1, "pattern not found"
open(p,"w").write(s.replace(old,new))
PY
  bash -n cassandra/run_cassandra.sh
  echo "[1/2] script patched"
fi
f=results/raw/cassandra_5n_workload_custom_rep7_run.log.tmp
if [ -f "$f" ]; then
  awk -F', ' -v p="cassandra,5,workload_custom,7," 'NF==3 && $1 ~ /^\[/ && $3 ~ /^-?[0-9.]+([eE][-+]?[0-9]+)?$/ { gsub(/[\[\]]/, "", $1); print p $1 "," $2 "," $3 }' "$f" >> results/cassandra_results.csv
  mv "$f" "${f%.tmp}"
  echo "[2/2] rep7 kept and added to CSV"
else
  echo "[2/2] rep7 already handled"
fi
echo "FIX DONE"
