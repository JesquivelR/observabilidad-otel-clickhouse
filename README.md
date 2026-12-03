# Observabilidad con OpenTelemetry y ClickHouse

Laboratorio para recolectar trazas, metricas y logs con el OpenTelemetry Collector y guardarlos en ClickHouse.

## Arquitectura

```
app (Flask instrumentada) --OTLP--> collector --> ClickHouse
```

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

Estado actual: el collector recibe OTLP y lo imprime en su salida. El envio a ClickHouse se agrega en el siguiente paso.

## Costos

Todo corre en local, sin recursos en la nube.
