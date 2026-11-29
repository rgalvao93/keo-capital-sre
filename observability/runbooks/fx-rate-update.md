# Runbook: Atualização de Taxa de Câmbio (Cross-border)

## Severidade
**SEV-3** (Médio)

## Quando usar
- Taxa desatualizada (monitor `keo.fx.rate_age.seconds > 900` para par ativo)
- Necessidade de correção manual de taxa durante incidente

## Procedimento
1. Conectar ao Mongo: `mongo keo-capital`
2. Atualizar documento em `fx_rates`:
   ```js
   db.fx_rates.updateOne(
     { _id: "USD-BRL" },
     { $set: { rate: 5.1, updatedAt: new Date(), updatedBy: "ops@keo", source: "manual" } }
   )
   ```
3. Validar: `db.fx_rates.findOne({ _id: "USD-BRL" })`
4. Aguardar cache local expirar (até 60s) ou reiniciar cross-border-fx
5. Verificar monitor `keo.fx.rate_age.seconds` voltando ao normal

## Rollback
Restaurar valor anterior a partir do histórico/backup.

## Análise no Datadog

### Métricas-chave
- `keo.fx.rate_age.seconds`
- `keo.crossborder.fx.error_rate`
- `keo.crossborder.transaction.success_rate`

### Queries
```
# Idade da taxa de câmbio (segundos) por par
avg(last_5m):avg:keo.fx.rate_age.seconds{*} by {pair}

# Taxa de erro de câmbio
avg(last_5m):avg:keo.crossborder.fx.error_rate{*}

# Taxa de sucesso de transações cross-border
avg(last_15m):avg:keo.crossborder.transaction.success_rate{*}
```

### Dashboards
- Dashboard Cross-border (`docs/dashboards/dashboards.md` §7) — FX Error Rate
- Dashboard de Dependências Externas (`docs/dashboards/dashboards.md` §8) — FX Provider Availability

### Traces e Logs
- Datadog APM → `service:cross-border-fx`, `env:prod` → traces de consulta de taxa
- Logs Explorer → `service:cross-border-fx status:error` nas últimas 15 min
- MongoDB: verificar collection `fx_rates` (`updatedAt` do par afetado)

### Interpretação
- `keo.fx.rate_age.seconds > 900` para par ativo → taxa desatualizada
- Taxa desatualizada + FX provider disponível → problema de atualização interna
- Taxa desatualizada + FX provider indisponível → problema no provedor

### Correlação
- Verificar scheduler de atualização de taxas
- Verificar conectividade com provedor de FX