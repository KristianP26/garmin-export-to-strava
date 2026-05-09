#!/usr/bin/env bash
# Re-run upload_export.py until everything is synced or Strava's daily limit hits.
# Edit EXPORT_DIR and TOTAL below for your export.

set -u

EXPORT_DIR="${EXPORT_DIR:-export}"
BEFORE="${BEFORE:-}"  # e.g. 2026-05-01; empty = no filter
TOTAL="${TOTAL:-0}"   # expected total synced count for early "ALL DONE" exit; 0 = ignore

before_arg=()
[ -n "$BEFORE" ] && before_arg=(--before "$BEFORE")

for i in $(seq 1 15); do
    echo "=== Batch $i at $(date '+%H:%M:%S') ==="
    python3 upload_export.py "$EXPORT_DIR" "${before_arg[@]}"
    exit_code=$?
    synced=$(python3 -c "import sqlite3; print(sqlite3.connect('synced.db').execute('SELECT COUNT(*) FROM synced').fetchone()[0])")
    echo "=== DB synced: $synced ==="
    if [ "$TOTAL" -gt 0 ] && [ "$synced" -ge "$TOTAL" ]; then
        echo "=== ALL DONE ==="
        break
    fi
    if [ "$exit_code" -eq 2 ]; then
        echo "=== Daily Strava limit hit. Stopping. Resume after midnight UTC. ==="
        break
    fi
    echo "=== Sleep 960s for 15-min rate-limit reset ==="
    sleep 960
done
