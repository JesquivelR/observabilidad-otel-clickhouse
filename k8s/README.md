# Version para Kubernetes (kind)

Despliega el mismo flujo del Compose en un cluster local: el Collector como Deployment y ClickHouse gestionado por el operador de Altinity.

## Requisitos

- Docker, `kind` y `kubectl`.

## Pasos

```bash
kind create cluster --config k8s/kind-config.yaml

# Operador de ClickHouse (version fija)
kubectl apply -f https://raw.githubusercontent.com/Altinity/clickhouse-operator/0.24.0/deploy/operator/clickhouse-operator-install-bundle.yaml

kubectl apply -f k8s/namespace.yaml

# La clave se crea en el cluster, no se guarda en el repositorio
kubectl -n observabilidad create secret generic clickhouse-credenciales \
  --from-literal=usuario=otel \
  --from-literal=password="$(openssl rand -hex 16)"

kubectl apply -f k8s/clickhouse.yaml
kubectl apply -f k8s/collector.yaml
kubectl -n observabilidad get pods
```

Para enviar datos desde tu maquina:

```bash
kubectl -n observabilidad port-forward svc/otel-collector 4318:4318
```

## Notas

- El Collector exporta a `clickhouse-otel:9000`, el servicio que crea el operador para la instalacion `otel`.
- `otel/networks/ip: "::/0"` permite conexiones desde cualquier pod del cluster; en un entorno real se limita a la red de pods.
- Los manifiestos se escribieron sin poder ejecutarlos en kind; conviene revisar la salida de `kubectl get chi -n observabilidad` en la primera prueba.
