#!/usr/bin/env bash
# Applies db/migrations/V*.sql in version order with the mysql client, recording each in
# aoef_schema_history. (Same files the flyway image in stack/ uses; no Java needed here.)
set -euo pipefail
DIR="${1:-/opt/aoe-forever/src/db/migrations}"
DB=faf
mysql "$DB" -e "CREATE TABLE IF NOT EXISTS aoef_schema_history (version INT PRIMARY KEY, script VARCHAR(255) NOT NULL, applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)"
applied=$(mysql -N "$DB" -e "SELECT version FROM aoef_schema_history")
n=0
for base in $(ls "$DIR" | grep -E '^V[0-9]+__.*\.sql$' | sort -V); do
  f="$DIR/$base"
  v=${base#V}; v=${v%%__*}
  if grep -qx "$v" <<<"$applied"; then continue; fi
  echo "  applying $base"
  mysql "$DB" < "$f"
  mysql "$DB" -e "INSERT INTO aoef_schema_history (version, script) VALUES ($v, '$base')"
  n=$((n+1))
done
echo "  $n migration(s) applied"
