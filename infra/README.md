# Keo Capital SRE — Infraestrutura (infra/)

> Infraestrutura local e de chaos engineering. Visão geral e convenções no [README raiz](../README.md).

## Localização no repositório

- `mongo/init/` — scripts de inicialização do MongoDB (schema, índices, seed).
- `chaos/` — chaos engineering (experimentos Chaos Mesh e scripts locais).

## Árvore

```
infra/
├── mongo/
│   └── init/
│       ├── 01-keo-schema.js          # schema, índices e seed de clientes
│       ├── 02-audit-events.js
│       ├── 02-fx-rates.js
│       ├── 02-kyc-verifications.js
│       └── 02-outbox-events.js
└── chaos/
    ├── README.md                     # metodologia, experimentos, game day
    ├── experiments/                  # manifests Chaos Mesh (YAML)
    │   ├── 01-payment-api-pod-kill.yaml
    │   ├── 02-mongodb-latency.yaml
    │   ├── 03-mastercard-latency.yaml
    │   └── 05-payment-api-cpu-stress.yaml
    └── scripts/                      # injeção de falha local (Docker Compose)
        ├── README.md
        ├── local-pod-kill.sh
        ├── local-latency-inject.sh
        └── rollback.sh
```

## MongoDB (mongo/init)

- Banco: `keo-capital`. Coleções: `customers`, `cards`, `credit_applications`, `transactions`.
- Os scripts em `mongo/init/` são montados no container MongoDB e executados **apenas quando o volume `mongodb_data` está vazio**.
- Se um script falhar, o entrypoint do Mongo aborta e o container sai; os serviços passam a falhar com `UnknownHostException: mongodb`.
- Para reproduzir o CI (ou reexecutar init), use `docker compose down -v` antes do `up`.

### Como rodar

```bash
# subir stack (executa init se volume vazio)
make up
# ou
docker compose up -d

# reexecutar init do zero
docker compose down -v
docker compose up -d
```

Verificar: `docker compose logs mongodb`.

## Chaos Engineering (chaos/)

Valida resiliência dos serviços críticos via experimentos controlados. Detalhes completos em [`chaos/README.md`](chaos/README.md).

### Experimentos catalogados

| ID | Experimento | Alvo | Tipo |
|---|---|---|---|
| CE-01 | `payment-api-pod-kill` | payment-api | PodChaos (kill) |
| CE-02 | `mongodb-latency` | mongodb | NetworkChaos (delay) |
| CE-03 | `kafka-partition-failure` | kafka | NetworkChaos (partition) |
| CE-04 | `mastercard-latency` | payment-api → mastercard | NetworkChaos (delay) |
| CE-05 | `payment-api-cpu-stress` | payment-api | StressChaos (cpu) |

### Como rodar

Kubernetes (Chaos Mesh):

```bash
helm repo add chaos-mesh https://charts.chaos-mesh.org
helm install chaos-mesh chaos-mesh/chaos-mesh -n chaos-mesh --create-namespace
kubectl apply -f infra/chaos/experiments/01-payment-api-pod-kill.yaml
kubectl delete -f infra/chaos/experiments/01-payment-api-pod-kill.yaml
```

Docker Compose (local):

```bash
make up
./infra/chaos/scripts/local-pod-kill.sh
docker compose up -d payment-api
```

Princípios: blast radius controlado, abort criteria nos SLOs, rollback automático por TTL, observabilidade em tempo real, game day quinzenal. Cada experimento referencia um runbook em `observability/runbooks/`.

## Referências

- [README raiz](../README.md)
- [observability/README.md](../observability/README.md) — monitors e runbooks.
- [docs/slos/slos.md](../docs/slos/slos.md) — thresholds de SLO.