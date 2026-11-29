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
└── runbooks/                    # 13 runbooks (um por cenário de incidente)
```

Total: 44 monitors + 13 runbooks.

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

13 runbooks em `runbooks/`, um por cenário de incidente (ex.: `payment-service-unavailable.md`, `card-authorization-failure.md`, `working-capital-processing-delay.md`). Estrutura padrão:

```markdown
# Runbook: <Nome>

## Severidade        # SEV-1..SEV-4
## Sintomas
## Impacto
## Diagnóstico
## Mitigação / Resolução
## Pós-incidente
```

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