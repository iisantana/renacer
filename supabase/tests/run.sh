#!/usr/bin/env bash
# Crea una base temporal, aplica shim + migraciones + seed y ejecuta las pruebas.
# Requiere psql y acceso a un servidor (variables PGHOST, PGPORT, PGUSER).
set -euo pipefail
cd "$(dirname "$0")/.."
DB="renacer_test_$$"
createdb "$DB"; trap 'dropdb --if-exists --force "$DB"' EXIT
run() { psql -X -q -t -o /dev/null -v ON_ERROR_STOP=1 -d "$DB" "$@"; }
run -f tests/00_supabase_shim.sql
for f in migrations/*.sql; do run -1 -f "$f"; done
run -1 -f seed.sql
for f in tests/*_test.sql; do echo "▶ $f"; psql -X -q -At -v ON_ERROR_STOP=1 -d "$DB" -f "$f" | tail -1; done
echo "✔ Migraciones y pruebas correctas"
