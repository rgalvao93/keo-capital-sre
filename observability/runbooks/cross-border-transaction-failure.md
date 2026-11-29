# Runbook: Erro de Câmbio (Cross-border)

## Severidade
**SEV-2** (Alto)

## Sintomas
- Alerta: `keo.crossborder.fx.error_rate > 0.5%`
- Alerta: `keo.external.fx.availability < 99.5%`
- Transações cross-border falhando com erro de câmbio
- Dashboard Cross-border mostrando queda

## Impacto
- Transações internacionais não processadas
- Clientes não conseguem fazer pagamentos cross-border
- Experiência degradada

## Diagnóstico

### 1. Verificar provedor de câmbio
- [ ] Verificar status do provedor de FX
- [ ] Verificar se há manutenção programada
- [ ] Verificar conectividade com API de câmbio

### 2. Verificar cross-border-fx
- [ ] Verificar logs de erro
- [ ] Verificar se há transações travadas
- [ ] Verificar cache de taxas

### 3. Verificar infraestrutura
- [ ] Verificar pods de cross-border-fx
- [ ] Verificar conexões com banco de dados

## Ações de Mitigação

### Se problema no provedor de FX
1. Verificar status do provedor
2. Tentar retry com backoff
3. Considerar provedor alternativo (se disponível)

### Se problema interno
1. Reiniciar pods de cross-border-fx
2. Limpar cache de taxas
3. Verificar e corrigir código

## Escalonamento

| Tempo | Ação |
|---|---|
| 0-15 min | SRE on-call investiga |
| 15-30 min | Escalar para tech lead de payments |
| 30+ min | Escalar para Head of Technology |

## Comunicação

- **Slack**: #incidents-payments
- **Clientes**: Notificar se > 1 hora

## Análise no Datadog

### Métricas-chave
- `keo.crossborder.fx.error_rate`, `transaction.success_rate`, `transaction.latency_p99`
- `keo.external.fx.availability`
- `keo.crossborder.transaction.volume{region}`

### Queries
```
# Taxa de erro de câmbio
avg(last_15m):avg:keo.crossborder.fx.error_rate{*}

# Taxa de sucesso de transações cross-border
avg(last_15m):avg:keo.crossborder.transaction.success_rate{*}

# Latência P99 de transação
avg(last_15m):p99:keo.crossborder.transaction.latency{*}

# Disponibilidade do provedor FX
avg(last_15m):avg:keo.external.fx.availability{*}

# Volume por região
sum(last_1h):sum:keo.crossborder.transaction.volume{*} by {region}
```

### Dashboards
- Dashboard Cross-border (`docs/dashboards/dashboards.md` §7) — Success Rate, Latency, FX Error Rate, Mastercard Latency
- Dashboard de Dependências Externas (`docs/dashboards/dashboards.md` §8) — FX Provider Availability

### Traces e Logs
- Datadog APM → `service:cross-border-fx`, `env:prod` → traces de transação/câmbio
- Logs Explorer → `service:cross-border-fx status:error` nas últimas 15 min
- Filtrar por `resource_name:exchangeRate` ou `convertCurrency`

### Interpretação
- FX error rate > 0.5% + FX provider availability < 99.5% → problema no provedor de FX
- FX error rate > 0.5% + provider ok → problema interno (cache de taxas/código)
- Latência P99 > 5s → degradação de câmbio ou rede
- Volume por região com queda → problema regional

### Correlação
- Verificar status page do provedor de FX
- Verificar cache de taxas (`fx_rates` collection)

## Métricas a Monitorar Durante Incidente

```
keo.crossborder.fx.error_rate
keo.external.fx.availability
keo.crossborder.transaction.success_rate
keo.crossborder.transaction.volume
```