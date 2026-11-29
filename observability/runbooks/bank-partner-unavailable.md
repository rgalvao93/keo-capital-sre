# Runbook: Indisponibilidade de Banco Parceiro

## Severidade
**SEV-2** (Alto)

## Sintomas
- Alerta: `keo.external.bank.availability < 99.5%`
- Disbursement de working capital falhando
- Dashboard de dependências mostrando banco offline

## Impacto
- Working capital não sendo disbursed
- Clientes afetados
- Experiência degradada

## Diagnóstico

### 1. Verificar status do banco
- [ ] Verificar status page do banco
- [ ] Verificar se há manutenção programada
- [ ] Verificar conectividade com API bancária

### 2. Verificar credit-service
- [ ] Verificar logs de erro
- [ ] Verificar se há transações travadas
- [ ] Verificar fila de disbursement

## Ações de Mitigação

### Se problema no banco
1. Comunicar clientes sobre delay
2. Tentar retry com backoff
3. Verificar se há banco alternativo

### Se problema interno
1. Reiniciar pods de credit-service
2. Reprocessar transações travadas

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
- `keo.external.bank.availability`
- `keo.external.bank.disbursement.latency_p95`
- `keo.working_capital.disbursement.success_rate`, `volume`

### Queries
```
# Disponibilidade do banco (últimos 15 min)
avg(last_15m):avg:keo.external.bank.availability{*}

# Latência de disbursement P95
avg(last_15m):p95:keo.external.bank.disbursement.latency{*}

# Taxa de sucesso de disbursement
avg(last_15m):avg:keo.working_capital.disbursement.success_rate{*}

# Volume de disbursement por banco
sum(last_1h):sum:keo.working_capital.disbursement.volume{*} by {bank}
```

### Dashboards
- Dashboard de Dependências Externas (`docs/dashboards/dashboards.md` §8) — Bank Availability, Disbursement Latency
- Dashboard Workeo (`docs/dashboards/dashboards.md` §5) — Disbursement Success Rate

### Traces e Logs
- Datadog APM → `service:credit-service`, `env:prod` → traces de disbursement
- Logs Explorer → `service:credit-service status:error` nas últimas 15 min
- Filtrar por `bank` ou `dependency`

### Interpretação
- Bank availability < 99.5% + disbursement failing → problema no banco parceiro
- Bank availability ok + disbursement failing → problema interno (credit-service)
- Latência de disbursement alta + availability ok → degradação parcial do banco

### Correlação
- Verificar status page do banco parceiro
- Verificar se há manutenção programada

## Métricas a Monitorar Durante Incidente

```
keo.external.bank.availability
keo.external.bank.disbursement.latency_p95
keo.working_capital.disbursement.success_rate
```