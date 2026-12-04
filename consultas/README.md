# Consultas de ejemplo

Consultas SQL sobre las tablas que crea el exportador de ClickHouse del Collector
(`otel_traces`, `otel_logs` y las tablas de metricas) en la base `otel`.

| Archivo | Que responde |
|---|---|
| `01-latencia-p95.sql` | Latencia p50, p95 y p99 por servicio y operacion, por minuto |
| `02-errores-por-servicio.sql` | Solicitudes, errores y porcentaje de error por servicio |
| `03-errores-recientes.sql` | Ultimas trazas con error y su mensaje |
| `04-logs-de-una-traza.sql` | Logs de una traza concreta |

## Uso

Con el Compose levantado y algo de trafico (`curl localhost:8080/pagos` y
`curl localhost:8080/pagos/error`):

```bash
./consultas/ejecutar.sh consultas/01-latencia-p95.sql
```

`Duration` se guarda en nanosegundos, por eso las consultas dividen entre `1e6`
para mostrar milisegundos. Los nombres de columnas dependen de la version del
exportador; si una consulta falla, revisa el esquema con
`DESCRIBE TABLE otel.otel_traces`.
