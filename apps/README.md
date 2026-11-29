# Keo Capital SRE — Microserviços (apps/)

> Código de simulação dos microserviços Spring Boot da Keo Capital. Visão geral, SLOs, tags e convenções no [README raiz](../README.md) e em [AGENTS.md](../AGENTS.md).

## Localização no repositório

Este diretório (`apps/`) contém os microserviços e o módulo compartilhado `common/`. A infraestrutura (MongoDB, chaos) está em [`../infra/`](../infra/), a observabilidade em [`../observability/`](../observability/) e os testes de performance em [`../tests/`](../tests/).

## Stack Tecnológica

| Componente | Tecnologia |
|---|---|
| **Backend** | Java 21 + Spring Boot 3.5.16 |
| **Banco de dados** | MongoDB 7.0 |
| **Message Broker** | Apache Kafka 7.5 |
| **Cache** | Redis 7.2 |
| **Observabilidade** | Datadog APM (dd-trace-java) |
| **Infra** | Docker Compose |
| **Blockchain** | Mock Service (simulação) |

## Árvore

```
apps/
├── common/                    # Modelos compartilhados (Card, CreditApplication, Customer, KycVerification, Transaction, AmountUtils)
├── payment-api/               # API de pagamentos (porta 8080)
├── credit-service/            # Serviço de crédito (porta 8081)
├── travel-card-service/       # Serviço de cartão de viagem (porta 8082)
├── cross-border-fx/           # Serviço de câmbio cross-border (porta 8083)
├── blockchain-mock/           # Mock de blockchain (porta 8084)
└── traffic-simulator/         # Simulador de tráfego (porta 8085)
```

## Serviços e Portas

| Módulo | Porta | Descrição | Health check |
|---|---|---|---|
| `payment-api` | 8080 | Autorização de cartão, pagamentos, criação de cartão | `/actuator/health` |
| `credit-service` | 8081 | Avaliação/aprovação de crédito, working capital | `/actuator/health` |
| `travel-card-service` | 8082 | Criação e transações de cartão de viagem | `/actuator/health` |
| `cross-border-fx` | 8083 | Conversão de câmbio e transações cross-border | `/actuator/health` |
| `blockchain-mock` | 8084 | Execução/status de transações blockchain (mock) | `/actuator/health` (Redis desabilitado) |
| `traffic-simulator` | 8085 | Gerador de tráfego para testes/observabilidade | `/actuator/health` |
| `common` | — | Biblioteca compartilhada (sem porta) | — |

## MongoDB

O banco `keo-capital` utiliza as seguintes coleções:

- `customers` — clientes, região, status e produtos contratados
- `cards` — cartões virtuais e físicos emitidos
- `credit_applications` — avaliações e solicitações de crédito
- `transactions` — pagamentos, autorizações, disbursements e transações internacionais

O schema, os índices e os dados iniciais dos clientes são aplicados por
[`../infra/mongo/init/01-keo-schema.js`](../infra/mongo/init/01-keo-schema.js) em novas instalações (os scripts só rodam com o volume `mongodb_data` vazio).

## Comandos de Build por Módulo

Build completo (raiz, todos os módulos):

```bash
mvn -B clean verify
```

Build de um módulo isolado (com dependências):

```bash
mvn -pl apps/payment-api -am clean package -DskipTests
mvn -pl apps/credit-service -am clean package -DskipTests
mvn -pl apps/travel-card-service -am clean package -DskipTests
mvn -pl apps/cross-border-fx -am clean package -DskipTests
mvn -pl apps/blockchain-mock -am clean package -DskipTests
mvn -pl apps/traffic-simulator -am clean package -DskipTests
```

Ou via Makefile (raiz):

```bash
make build   # mvn clean compile
make test    # mvn test
make verify  # build completo
```

Executar um serviço localmente:

```bash
java -jar apps/payment-api/target/payment-api-1.0.0.jar
```

Subir via Docker Compose:

```bash
docker compose up -d --build payment-api
```

## Como rodar (stack completa)

### 1. Baixar o Datadog Java Agent
```bash
wget -O dd-java-agent.jar https://dtdg.co/latest-java-tracer
```

### 2. Configurar variáveis de ambiente
```bash
export DD_API_KEY=sua_api_key
export DD_APP_KEY=sua_app_key
```

### 3. Subir a infraestrutura
```bash
docker compose up -d
```

### 4. Build e rodar os serviços
```bash
mvn clean install -DskipTests
docker compose up -d --build
```

### 5. Verificar health checks
```bash
curl http://localhost:8080/actuator/health
curl http://localhost:8081/actuator/health
curl http://localhost:8082/actuator/health
curl http://localhost:8083/actuator/health
curl http://localhost:8084/actuator/health
```

### 6. Testar endpoints
```bash
# Autorização de cartão
curl -X POST http://localhost:8080/api/v1/card/authorize \
  -H "Content-Type: application/json" \
  -d '{"customerId":"CUST-001","region":"latam","product":"keo-travel","amount":150.0}'

# Avaliação de crédito
curl -X POST http://localhost:8081/api/v1/credit/evaluate \
  -H "Content-Type: application/json" \
  -d '{"customerId":"CUST-001","region":"latam","product":"workeo","requestedAmount":5000.0}'

# Conversão de câmbio
curl -X POST http://localhost:8083/api/v1/fx/convert \
  -H "Content-Type: application/json" \
  -d '{"from":"USD","to":"BRL","amount":1000.0}'

# Transação blockchain
curl -X POST http://localhost:8084/api/v1/blockchain/execute \
  -H "Content-Type: application/json" \
  -d '{"type":"PAYMENT","amount":500.0,"from":"buyer","to":"supplier"}'
```

## Endpoints

### Payment API (8080)
- `POST /api/v1/card/authorize` — Autorização de cartão
- `POST /api/v1/card/create` — Criação de cartão virtual
- `GET /api/v1/card/{id}` — Consulta de cartão
- `POST /api/v1/payment/process` — Processamento de pagamento
- `GET /api/v1/payment/{id}/status` — Status de pagamento

### Credit Service (8081)
- `POST /api/v1/credit/evaluate` — Avaliação de crédito
- `POST /api/v1/credit/approve` — Aprovação de crédito
- `GET /api/v1/credit/{id}/status` — Status de crédito
- `POST /api/v1/working-capital/request` — Solicitação de working capital
- `POST /api/v1/working-capital/disburse` — Disbursement

### Travel Card Service (8082)
- `POST /api/v1/travel/card/create` — Criação de cartão de viagem
- `GET /api/v1/travel/card/{id}` — Consulta de cartão
- `POST /api/v1/travel/transaction` — Transação de viagem
- `GET /api/v1/travel/report` — Relatório de gastos

### Cross-border FX (8083)
- `POST /api/v1/fx/convert` — Conversão de câmbio
- `GET /api/v1/fx/rate` — Consulta de taxa
- `POST /api/v1/crossborder/transaction` — Transação cross-border

### Blockchain Mock (8084)
- `POST /api/v1/blockchain/execute` — Execução de transação blockchain
- `GET /api/v1/blockchain/status/{txHash}` — Status de transação

## Observabilidade

Todos os serviços estão instrumentados com Datadog APM (dd-trace-java) e enviam traces, métricas customizadas e logs. Os monitors estão em [`../observability/monitors/`](../observability/monitors/) e os runbooks em [`../observability/runbooks/`](../observability/runbooks/). Dashboards documentados em `docs/dashboards/dashboards.md`.

## Referências

- [README raiz](../README.md) — visão geral do projeto.
- [AGENTS.md](../AGENTS.md) — convenções, tags, SLOs e matriz de versões.
- [docs/slos/slos.md](../docs/slos/slos.md) — SLOs/SLIs por produto.