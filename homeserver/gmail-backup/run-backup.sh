#!/bin/sh
# Run the Gmail backup once. Intended to be called from cron (see
# ../crons/cron_backup.txt). Run from anywhere.
set -e
cd "$(dirname "$0")"
docker compose run --rm gmail-backup
