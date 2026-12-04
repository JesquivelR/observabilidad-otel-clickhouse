# Observabilidad con OpenTelemetry y ClickHouse

Laboratorio para recolectar trazas, metricas y logs con el OpenTelemetry Collector y guardarlos en ClickHouse.

## Arquitectura

```
                    OTLP (HTTP :4318 / gRPC :4317)
app (Flask) -----------------------------------> collector --> ClickHouse (base otel) <-- Grafana
api-pagos-demo      trazas, metricas y logs       memory_limiter    otel_traces            dashboard
                                                  batch             otel_logs              "Resumen de servicios"
                                                                    otel_metrics_*
```

| Componente | Imagen | Funcion |
|------------|--------|---------|
| `app` | construida desde `app/` | API Flask con auto-instrumentacion de OpenTelemetry; emite trazas, metricas y logs por OTLP. |
| `collector` | `otel/opentelemetry-collector-contrib` | Recibe OTLP, limita memoria, agrupa en lotes y exporta a ClickHouse. |
| `clickhouse` | `clickhouse/clickhouse-server` | Almacena las tres senales en tablas columnares con retencion de 72 horas. |
| `grafana` | `grafana/grafana` | Muestra el dashboard provisionado desde archivos. |

Flujo: la aplicacion nunca habla con ClickHouse; solo conoce el collector. Cambiar de destino (otro almacenamiento, otro backend) implica editar `collector/config.yaml` sin tocar la aplicacion. Las consultas de `consultas/` y los paneles de Grafana leen las mismas tablas.

Estructura del repositorio:

- `app/`: API de ejemplo instrumentada.
- `collector/config.yaml`: receptores, procesadores y exportador.
- `consultas/`: consultas SQL de ejemplo y script para ejecutarlas.
- `grafana/`: datasource y dashboard como codigo.

## Requisitos

- Docker con Compose v2.

## Uso

```bash
cp .env.example .env      # cambia la clave de ClickHouse
docker compose up -d --build
curl http://localhost:8080/pagos
curl http://localhost:8080/pagos/error
docker compose logs collector | tail
```

El collector recibe OTLP y exporta trazas, metricas y logs a ClickHouse (base `otel`). El exportador crea las tablas al arrancar y aplica una retencion de 72 horas. Para comprobarlo:

```bash
docker compose exec clickhouse clickhouse-client --user otel --password "$CLICKHOUSE_PASSWORD" \
  --query "SELECT count() FROM otel.otel_traces"
```

Las tablas son `otel_traces`, `otel_logs` y varias `otel_metrics_*` (gauge, sum, histogram). Las consultas de ejemplo estan en `consultas/`.

## Dashboard en Grafana

El Compose levanta Grafana en `http://localhost:3000` (usuario `admin`, clave en `GRAFANA_PASSWORD` de `.env`). El datasource de ClickHouse y el dashboard "Resumen de servicios" se cargan solos desde `grafana/provisioning/` y `grafana/dashboards/`, sin configurar nada a mano.

El dashboard tiene cuatro paneles construidos con las mismas consultas de `consultas/`: latencia p95 por servicio, solicitudes por minuto, porcentaje de errores y una tabla de errores recientes. El plugin `grafana-clickhouse-datasource` se instala al arrancar el contenedor, por lo que la primera vez necesita salida a internet.

## Costos

Todo corre en local, sin recursos en la nube.
