-- Logs asociados a una traza concreta. Reemplaza el valor de TraceId por uno
-- obtenido con 03-errores-recientes.sql.
SELECT
    Timestamp,
    ServiceName AS servicio,
    SeverityText AS nivel,
    Body AS mensaje
FROM otel.otel_logs
WHERE TraceId = '00000000000000000000000000000000'
ORDER BY Timestamp;
