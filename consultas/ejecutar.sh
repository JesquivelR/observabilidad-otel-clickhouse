#!/usr/bin/env bash
# Ejecuta una consulta de esta carpeta dentro del contenedor de ClickHouse.
# Uso: ./consultas/ejecutar.sh consultas/01-latencia-p95.sql
set -euo pipefail

if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
  echo "Uso: $0 <archivo.sql>" >&2
  exit 1
fi

if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

docker compose exec -T clickhouse clickhouse-client \
  --user "${CLICKHOUSE_USER:-otel}" \
  --password "${CLICKHOUSE_PASSWORD:?define CLICKHOUSE_PASSWORD en .env}" \
  --format PrettyCompact < "$1"
