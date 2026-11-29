# Runbook: Falha de Disbursement (Working Capital)

## Severidade
**SEV-2** (Alto)

## Sintomas
- Alerta: `keo.external.bank.availability < 99.5%`
- Alerta: `keo.working_capital.disbursement.latency_p95 > 5s`
- Clientes reportando que working capital não está sendo disbursed
- Dashboard Workeo mostrando queda em disbursement

## Impacto
- Clientes não recebem working capital
- Experiência degradada
- Possível perda de clientes

## Diagnóstico

### 1. Verificar status dos bancos parceiros
- [ ] Verificar status page dos bancos
- [ ] Verificar se há manutenção programada
- [ ] Verificar conectividade com APIs bancárias

### 2. Verificar credit-service
- [ ] Verificar logs de erro do credit-service
- [ ] Verificar status do disbursement queue
- [ ] Verificar se há transações travadas

### 3. Verificar infraestrutura
- [ ] Verificar pods de credit-service
- [ ] Verificar conexões com banco de dados
- [ ] Verificar connection pool

## Ações de Mitigação

### Se problema nos bancos parceiros
1. Tentar retry com backoff
2. Comunicar clientes sobre delay
3. Verificar se há banco alternativo disponível

### Se problema interno
1. Reiniciar pods de credit-service
2. Reprocessar transações travadas
3. Verificar e corrigir código

## Escalonamento

| Tempo | Ação |
|---|---|
| 0-15 min | SRE on-call investiga |
| 15-30 min | Escalar para tech lead de credit |
| 30+ min | Escalar para Head of Technology |

## Comunicação

- **Slack**: #incidents-credit
- **Clientes**: Notificar se > 1 hora

## Análise no Datadog

### Métricas-chave
- `keo.external.bank.availability`, `disbursement.latency_p95`
- `keo.working_capital.disbursement.success_rate`, `volume`
- `keo.working_capital.request.volume`

### Queries
```
# Disponibilidade dos bancos parceiros
avg(last_15m):avg:keo.external.bank.availability{*}

# Latência de disbursement P95
avg(last_15m):p95:keo.external.bank.disbursement.latency{*}

# Taxa de sucesso de disbursement
avg(last_15m):avg:keo.working_capital.disbursement.success_rate{*}

# Volume de disbursement por banco
sum(last_1h):sum:keo.working_capital.disbursement.volume{*} by {bank}

# Volume de solicitações de working capital
sum(last_1h):sum:keo.working_capital.request.volume{*}
```

### Dashboards
- Dashboard Workeo (`docs/dashboards/dashboards.md` §5) — Disbursement Success Rate, Volume, Processing Time
- Dashboard de Dependências Externas (`docs/dashboards/dashboards.md` §8) — Bank Availability, Disbursement Latency

### Traces e Logs
- Datadog APM → `service:credit-service`, `env:prod` → traces de disbursement
- Logs Explorer → `service:credit-service status:error` nas últimas 15 min
- Filtrar por `resource_name:disburse` ou `processDisbursement`

### Interpretação
- Bank availability < 99.5% + disbursement failing → problema no banco parceiro
- Bank availability ok + disbursement failing → problema interno (credit-service/fila)
- Latência P95 > 5s → degradação (verificar connection pool/banco)
- Volume de request alto + disbursement baixo → backlog acumulando

### Correlação
- Verificar status page dos bancos parceiros
- Verificar fila de disbursement (Kafka/RabbitMQ lag)

## Métricas a Monitorar Durante Incidente

```
keo.external.bank.availability
keo.external.bank.disbursement.latency_p95
keo.working_capital.disbursement.success_rate
keo.working_capital.disbursement.volume
```