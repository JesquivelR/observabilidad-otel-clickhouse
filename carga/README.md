# Pruebas de carga con k6

`rampa.js` sube de 0 a 50 usuarios virtuales en dos minutos, mantiene la carga
30 segundos y baja. Los umbrales hacen fallar la ejecucion si no se cumplen:

| Umbral | Valor |
|--------|-------|
| Latencia p95 | menor a 500 ms |
| Latencia p99 | menor a 1000 ms |
| Errores en `/pagos` | menos del 1% |
| Verificaciones (`checks`) | mas del 99% |

La ruta `/pagos/error` falla a proposito para llenar los paneles de errores del
dashboard, por eso se marca como respuesta esperada y no cuenta en el umbral.

## Uso

Con el entorno levantado (`docker compose up -d`):

```bash
k6 run carga/rampa.js
# o con Docker, sin instalar k6:
docker run --rm -i --network host -e URL_BASE=http://localhost:8080 \
  grafana/k6:0.55.0 run - < carga/rampa.js
```

Mientras corre, el dashboard de Grafana muestra el aumento de solicitudes y la
latencia p95 en tiempo casi real.

## Prueba de humo en CI

`smoke.js` usa 2 usuarios durante 20 segundos y los mismos umbrales de errores.
El workflow `.github/workflows/smoke-k6.yml` levanta Compose (sin Grafana), corre
k6 con Docker y comprueba que `otel.otel_traces` tenga filas. Para repetirlo en
local:

```bash
docker run --rm -i --network host -e URL_BASE=http://localhost:8080 \
  grafana/k6:0.55.0 run - < carga/smoke.js
```
