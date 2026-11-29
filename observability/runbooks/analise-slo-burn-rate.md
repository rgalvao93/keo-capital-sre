# Runbook: Análise — SLO e Burn Rate

## Severidade
**N/A (analítico)** — Monitoramento contínuo de SLOs

## Objetivo
Ler o status de SLOs (compliance, error budget, burn rate) no Datadog, identificar quando um SLO está em risco de violação e decidir ações preventivas/corretivas antes de um incidente.

## Quando usar
- Revisão periódica de SLOs (semanal/mensal)
- Alerta de burn rate disparado (monitor `slo alert`)
- Planejamento de capacidade e priorização de melhorias
- Post-mortem (verificar impacto no error budget)

## SLOs principais (referência)
| SLO | SLI | Meta | Janela |
|---|---|---|---|
| Card Authorization Success Rate | `keo.payments.authorization.success_rate` | ≥ 99.5% | 30d |
| Payment Service Availability | `keo.payments.service.success_rate` | ≥ 99.9% | 30d |
| Workeo Disbursement | `keo.working_capital.disbursement.latency_p95` | < 5s | 30d |
| Keo Travel Card Creation | `keo.travel.card_creation.latency_p95` | < 3s | 30d |
| Cross-border Transaction Success Rate | `keo.crossborder.transaction.success_rate` | ≥ 99.0% | 30d |

## Passos de análise no Datadog

### 1. Abrir o SLO no Datadog
- Datadog → SLOs → selecionar o SLO → aba "Status" e "Error Budget".
- Verificar: compliance atual (%), error budget restante (%), burn rate.

### 2. Interpretar o burn rate
- Burn rate 1.0 = consumindo o budget no pace do SLO (saudável).
- Burn rate 2.0 = consumindo 2x mais rápido (esgotaria o budget em metade da janela) → alerta.
- Burn rate > 5 = consumo muito acelerado → risco iminente de violação.
- Thresholds configurados em `terraform/burn-rate.tf`: `error_budget("<slo_id>").over("30d").burn_rate() > 2`.

### 3. Analisar tendência do SLI
- Abrir o dashboard de SLO Compliance (`docs/dashboards/dashboards.md` §3).
- Timeseries do SLI nas últimas 24h/7d/30d: identificar degradação gradual vs pico.
- Comparar com deploys recentes e mudanças de tráfego.

### 4. Identificar causa da queima de budget
- Se SLI caiu: verificar monitors de erro/latência/dependência correspondentes.
- Se volume caiu: verificar throughput/anomalia (`analise-throughput-anomalia.md`).
- Se latência subiu: verificar `analise-triagem-alerta.md` e runbook de latência.

### 5. Decidir ação
- Burn rate < 1 e budget > 50%: saudável, monitorar.
- Burn rate 1-2 ou budget 20-50%: investigar causa, priorizar fix.
- Burn rate > 2 ou budget < 20%: incidente em potencial — seguir runbook de resposta correspondente e escalar.

## Interpretação dos resultados
- Error budget restante < 10%: janela de erro quase esgotada — qualquer falha adicional viola o SLO.
- Burn rate alto com SLI estável: pode ser volume baixo (poucos eventos) — verificar amostragem.
- Divergência entre SLO e monitor: SLO é baseado em eventos reais; monitor é baseado em métricas agregadas — checar janelas.

## Ações recomendadas
- SLO em risco: priorizar mitigação (rollback, escala, fix).
- SLO violado: post-mortem obrigatório, revisar thresholds/runbooks.
- Ajuste de SLO: apenas com justificativa de negócio (não afrouxar para mascarar problema).

## Runbooks vinculados
- `card-authorization-failure.md`, `payment-service-unavailable.md`, `working-capital-processing-delay.md`, `travel-card-creation-failure.md`, `cross-border-transaction-failure.md`
- `docs/slos/slos.md` — definição de SLOs/SLIs
- `terraform/slos.tf`, `terraform/burn-rate.tf` — IaC

## Exemplos de query
```
# Burn rate de um SLO (Datadog SLO alert)
error_budget("<slo_id>").over("30d").burn_rate()

# Taxa de sucesso de autorização (SLI)
avg(last_5m):avg:keo.payments.authorization.success_rate{*}

# Latência P95 de disbursement (SLI)
avg(last_5m):p95:keo.working_capital.disbursement.latency{*}

# Taxa de sucesso de transações cross-border (SLI)
avg(last_5m):avg:keo.crossborder.transaction.success_rate{*}
```

## Tags relevantes
`env`, `product`, `service`, `team`
