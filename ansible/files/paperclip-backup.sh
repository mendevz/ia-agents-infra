#!/bin/bash
# Back up Paperclip: a database dump plus an archive of its home, with checksums.
# Usage: paperclip-backup.sh backup | restore-test [dump-file]
set -euo pipefail

BACKUP_DIR=/var/backups/paperclip
HOME_DIR=/opt/paperclip/home
KEEP_DAYS=7

db_container() {
  local id
  id=$(docker ps -q --filter label=com.docker.compose.service=db --filter 'name=^paperclip-')
  [ "$(echo "$id" | wc -l)" -eq 1 ] && [ -n "$id" ] || { echo "expected exactly one Paperclip db container" >&2; exit 1; }
  echo "$id"
}

# Counts tables outside the system schemas, so a restore can be compared with the original.
table_count() {
  docker exec "$1" psql -U paperclip -d "$2" -tAc \
    "SELECT count(*) FROM information_schema.tables WHERE table_schema NOT IN ('pg_catalog','information_schema')"
}

backup() {
  local db stamp
  db=$(db_container)
  stamp=$(date +%Y%m%d-%H%M%S)
  umask 077
  mkdir -p "$BACKUP_DIR"

  # Written under a temporary name so a failed dump never looks like a good backup.
  docker exec "$db" pg_dump -U paperclip -Fc paperclip > "$BACKUP_DIR/db-$stamp.dump.tmp"
  mv "$BACKUP_DIR/db-$stamp.dump.tmp" "$BACKUP_DIR/db-$stamp.dump"

  # tar exits 1 when a file changes while it is read; the home is live, so that is accepted.
  tar -czf "$BACKUP_DIR/home-$stamp.tar.gz" -C "$HOME_DIR" . || [ $? -eq 1 ]

  (cd "$BACKUP_DIR" && sha256sum "db-$stamp.dump" "home-$stamp.tar.gz" > "SHA256SUMS-$stamp")
  find "$BACKUP_DIR" -type f -mtime +"$KEEP_DAYS" -delete
  echo "backup $stamp done"
}

restore_test() {
  local db dump stamp
  db=$(db_container)
  dump=${1:-$(ls -t "$BACKUP_DIR"/db-*.dump | head -1)}
  stamp=$(basename "$dump" .dump); stamp=${stamp#db-}

  (cd "$BACKUP_DIR" && sha256sum -c "SHA256SUMS-$stamp")

  docker exec "$db" psql -U paperclip -d postgres -c 'DROP DATABASE IF EXISTS restore_test' -c 'CREATE DATABASE restore_test' > /dev/null
  docker exec -i "$db" pg_restore -U paperclip -d restore_test --no-owner < "$dump"

  local original restored
  original=$(table_count "$db" paperclip)
  restored=$(table_count "$db" restore_test)
  docker exec "$db" psql -U paperclip -d postgres -c 'DROP DATABASE restore_test' > /dev/null

  [ "$original" = "$restored" ] || { echo "restore mismatch: $original tables vs $restored" >&2; exit 1; }
  echo "restore test OK: $restored tables restored from $(basename "$dump")"
}

case "${1:-}" in
  backup) backup ;;
  restore-test) restore_test "${2:-}" ;;
  *) echo "usage: $0 backup | restore-test [dump-file]" >&2; exit 2 ;;
esac
