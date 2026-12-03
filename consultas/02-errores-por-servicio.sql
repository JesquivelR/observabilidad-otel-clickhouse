-- Errores por servicio: total de spans de entrada, errores y porcentaje.
-- Un span cuenta como error si su estado es Error o si la respuesta HTTP es 5xx.
SELECT
    ServiceName AS servicio,
    count() AS solicitudes,
    countIf(StatusCode = 'Error' OR SpanAttributes['http.status_code'] LIKE '5%') AS errores,
    round(100 * errores / solicitudes, 2) AS porcentaje_error
FROM otel.otel_traces
WHERE SpanKind = 'Server'
  AND Timestamp >= now() - INTERVAL 1 HOUR
GROUP BY servicio
ORDER BY porcentaje_error DESC;
