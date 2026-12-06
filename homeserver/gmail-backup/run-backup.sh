#!/bin/sh
# Run the Gmail backup once. Intended to be called from cron (see
# ../crons/cron_backup.txt). Run from anywhere.
set -e
cd "$(dirname "$0")"
# Do not start a second backup while one is already running - concurrent
# runs would both append to the same mbox. The 2am cron hits this guard
# while the first full backup is still going.
if docker ps --format "{{.Names}}" | grep -q gmail-backup; then
  echo "$(date -u +%FT%TZ): backup already running, skipping this run"
  exit 0
fi
docker compose run --rm gmail-backup
