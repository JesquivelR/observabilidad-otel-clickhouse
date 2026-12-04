-- Ultimas trazas con error y el mensaje de la excepcion, para investigar la causa.
SELECT
    Timestamp,
    ServiceName AS servicio,
    SpanName AS operacion,
    TraceId,
    StatusMessage AS mensaje,
    round(Duration / 1e6, 2) AS duracion_ms
FROM otel.otel_traces
WHERE StatusCode = 'Error'
  AND Timestamp >= now() - INTERVAL 1 HOUR
ORDER BY Timestamp DESC
LIMIT 20;
