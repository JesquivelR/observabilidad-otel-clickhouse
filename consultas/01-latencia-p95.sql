-- Latencia p50, p95 y p99 por servicio y operacion, en milisegundos.
-- Solo spans de entrada (SERVER), de los ultimos 15 minutos, en ventanas de un minuto.
SELECT
    toStartOfMinute(Timestamp) AS minuto,
    ServiceName AS servicio,
    SpanName AS operacion,
    count() AS solicitudes,
    round(quantile(0.50)(Duration) / 1e6, 2) AS p50_ms,
    round(quantile(0.95)(Duration) / 1e6, 2) AS p95_ms,
    round(quantile(0.99)(Duration) / 1e6, 2) AS p99_ms
FROM otel.otel_traces
WHERE SpanKind = 'Server'
  AND Timestamp >= now() - INTERVAL 15 MINUTE
GROUP BY minuto, servicio, operacion
ORDER BY minuto DESC, p95_ms DESC;
