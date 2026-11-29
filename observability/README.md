# Keo Capital SRE — Observabilidade (observability/)

> Definições de monitors Datadog (em Markdown) e runbooks operacionais. Provisionamento via Terraform em [`../terraform/`](../terraform/). Visão geral no [README raiz](../README.md).

## Localização no repositório

- `monitors/` — um arquivo `.md` por monitor, agrupados por camada.
- `runbooks/` — um arquivo `.md` por runbook operacional.

## Árvore

```
observability/
├── monitors/
│   ├── infrastructure/          # 7 monitors (CPU, memória, disco, rede, host, 5xx, custo Datadog)
│   ├── application/             # 12 monitors (error rate, latência, throughput, DB/Redis, outbox)
│   ├── business/                # 9 monitors (auth success/latency, disponibilidade, travel card, working capital, cross-border)
│   ├── security/                # 4 monitors (PAN, fraude, WAF, audit de limite)
│   ├── external-dependencies/    # 9 monitors (Mastercard, bancos, KYC, FX)
│   └── incident-management/     # 3 monitors (MTTR SEV-1, MTTD, alert fatigue)
└── runbooks/                    # 19 runbooks (13 de resposta + 6 analíticos)
```

Total: 44 monitors + 19 runbooks.

## Monitors por camada

| Camada | Diretório | Quantidade | Foco |
|---|---|---|---|
| Infrastructure | `monitors/infrastructure/` | 7 | Compute, rede, storage, custo |
| Application | `monitors/application/` | 12 | APM, erros, latência, dependências internas |
| Business | `monitors/business/` | 9 | SLOs de negócio (auth, disponibilidade, working capital) |
| Security | `monitors/security/` | 4 | PCI-DSS, fraude, WAF, auditoria |
| External Dependencies | `monitors/external-dependencies/` | 9 | Mastercard, bancos, KYC, FX |
| Incident Management | `monitors/incident-management/` | 3 | MTTR, MTTD, fadiga de alertas |

## Padrão de arquivo — Monitor

Cada monitor segue a estrutura:

```markdown
# Monitor: <Nome>

## Descrição
## Tipo
## Query
## Thresholds
## Tags
## Notificação
## Runbook          # referência a observability/runbooks/<arquivo>.md
## Terraform        # bloco HCL correspondente
```

Tags obrigatórias (ver `docs/arquitetura/tags.md`): `env`, `region`, `service`, `team`, além de `product`, `severity`, `compliance` quando aplicável. Naming de métricas: `keo.<domínio>.<ação>.<métrica>`.

## Runbooks

19 runbooks em `runbooks/`: 13 de resposta a incidentes (um por cenário) e 6 analíticos (análise de métricas/alertas no Datadog). Estrutura padrão:

```markdown
# Runbook: <Nome>

## Severidade        # SEV-1..SEV-4 (ou "N/A (analítico)")
## Sintomas
## Impacto
## Diagnóstico
## Mitigação / Resolução
## Pós-incidente
```

### Runbooks de resposta a incidentes (13)
`authorization-latency-degradation.md`, `bank-partner-unavailable.md`, `card-authorization-failure.md`, `credit-approval-degradation.md`, `cross-border-transaction-failure.md`, `fraud-detected.md`, `fx-rate-update.md`, `mastercard-network-unavailable.md`, `payment-service-unavailable.md`, `pci-dss-audit-incident.md`, `pci-dss-security-incident.md`, `travel-card-creation-failure.md`, `working-capital-processing-delay.md`.

### Runbooks analíticos (6)
Casos de uso de análise de métricas e alertas no Datadog, sem duplicar a resposta a incidentes:
- `analise-triagem-alerta.md` — triagem de alerta disparado (real vs falso positivo)
- `analise-slo-burn-rate.md` — leitura de SLO, error budget e burn rate
- `analise-throughput-anomalia.md` — anomalia de volume/throughput
- `analise-infraestrutura-saturacao.md` — saturação de CPU/memória/disco/rede
- `analise-seguranca-compliance.md` — eventos de segurança e compliance
- `analise-fadiga-alertas-metricas-incidentes.md` — fadiga de alertas, MTTR/MTTD

### Convenção "Análise no Datadog"
- Runbooks de **resposta a incidentes** incluem uma seção `## Análise no Datadog` com métricas-chave, queries Datadog, dashboards, traces/logs, interpretação e correlação.
- Runbooks **analíticos** são eles próprios casos de uso de análise e contêm as mesmas subseções (Métricas-chave, Queries, Dashboards, Traces e Logs, Interpretação, Correlação) diretamente.

Isso centraliza a análise no próprio runbook, evitando arquivos separados.

Cada monitor referencia o runbook associado na seção `## Runbook`. Experimentos de chaos em `infra/chaos/` também referenciam runbooks.

## Como usar

- Editar/criar monitors seguindo o padrão acima; o bloco `## Terraform` deve ser espelhado em `terraform/monitors/*.tf`.
- Runbooks são consumidos pelo on-call e referenciados pelos monitors e experimentos de chaos.
- Provisionamento: `make tf-plan` / `make tf-apply` (ver `terraform/README.md`).

## Referências

- [README raiz](../README.md)
- [docs/slos/slos.md](../docs/slos/slos.md) — SLOs/SLIs.
- [docs/arquitetura/tags.md](../docs/arquitetura/tags.md) — convenção de tags.
- [terraform/README.md](../terraform/README.md) — IaC.