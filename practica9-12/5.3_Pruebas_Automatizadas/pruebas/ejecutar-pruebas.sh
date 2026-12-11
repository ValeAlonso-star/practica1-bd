#!/bin/sh
set -eu

cd "$(dirname "$0")"

export PGUSER="${PGUSER:-${POSTGRES_USER:-postgres}}"
export PGCONNECT_TIMEOUT=10

echo "=== PRUEBA 4.1: Universidad ==="
psql -X -w -v ON_ERROR_STOP=1 -d universidad_avanzada -f 04-universidad.sql

echo "=== PRUEBA 4.2: Disparadores ==="
psql -X -w -v ON_ERROR_STOP=1 -d boutique_2_2 -f 01-disparadores.sql

echo "=== PRUEBA 4.3: Procedimientos ==="
psql -X -w -v ON_ERROR_STOP=1 -d boutique_2_2 -f 02-procedimientos.sql

echo "=== PRUEBA 4.4: Permisos ==="
psql -X -w -v ON_ERROR_STOP=1 -d boutique_2_2 -f 03-permisos.sql

echo "TODAS LAS PRUEBAS SUPERADAS"
echo "Punto 5.3 completado"
