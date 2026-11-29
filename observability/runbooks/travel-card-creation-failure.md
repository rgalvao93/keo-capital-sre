# Runbook: Falha de Criação de Cartão (Keo Travel)

## Severidade
**SEV-2** (Alto)

## Sintomas
- Alerta: `keo.travel.card_creation.latency_p95 > 3s`
- Alerta: `keo.travel.card_creation.success_rate < 99.5%`
- Clientes reportando que não conseguem criar cartões de viagem
- Dashboard Keo Travel mostrando queda em criação de cartões

## Impacto
- Clientes não conseguem criar cartões de viagem
- Transações de viagem não processadas
- Experiência degradada

## Diagnóstico

### 1. Verificar integração com Mastercard
- [ ] Verificar status do Mastercard Network
- [ ] Verificar se há erros de API na criação de cartão
- [ ] Verificar logs de erro do travel-card-service

### 2. Verificar travel-card-service
- [ ] Verificar pods e recursos
- [ ] Verificar conexões com banco de dados
- [ ] Verificar cache Redis

### 3. Verificar infraestrutura
- [ ] Verificar CPU/memória dos pods
- [ ] Verificar rede

## Ações de Mitigação

### Se problema no Mastercard
1. Verificar status do Mastercard
2. Comunicar clientes sobre delay
3. Tentar retry com backoff

### Se problema interno
1. Reiniciar pods de travel-card-service
2. Escalar pods se necessário
3. Verificar e corrigir código

## Escalonamento

| Tempo | Ação |
|---|---|
| 0-15 min | SRE on-call investiga |
| 15-30 min | Escalar para tech lead de travel |
| 30+ min | Escalar para Head of Technology |

## Comunicação

- **Slack**: #incidents-travel
- **Clientes**: Notificar se > 1 hora

## Análise no Datadog

### Métricas-chave
- `keo.travel.card_creation.latency_p95`, `success_rate`
- `keo.external.mastercard.availability`, `latency_p99`

### Queries
```
# Taxa de sucesso de criação de cartão
avg(last_15m):avg:keo.travel.card_creation.success_rate{*}

# Latência P95 de criação
avg(last_15m):p95:keo.travel.card_creation.latency{*}

# Disponibilidade do Mastercard
avg(last_15m):avg:keo.external.mastercard.availability{*}

# Latência P99 do Mastercard
avg(last_15m):p99:keo.external.mastercard.latency{*}
```

### Dashboards
- Dashboard Keo Travel (`docs/dashboards/dashboards.md` §6) — Card Creation P95, Success Rate, Error Rate
- Dashboard de Dependências Externas (`docs/dashboards/dashboards.md` §8) — Mastercard Availability/Latency

### Traces e Logs
- Datadog APM → `service:travel-card-service`, `env:prod` → traces de criação de cartão
- Logs Explorer → `service:travel-card-service status:error` nas últimas 15 min
- Filtrar por `resource_name:createCard` ou `createVirtualCard`

### Interpretação
- Success rate < 99.5% + Mastercard availability ok → problema interno
- Success rate < 99.5% + Mastercard degraded → problema no Mastercard
- Latência P95 > 3s → degradação de criação (verificar cache/DB/Mastercard)

### Correlação
- Deploy recente no travel-card-service?
- Verificar status page do Mastercard

## Métricas a Monitorar Durante Incidente:

```
keo.travel.card_creation.latency_p95
keo.travel.card_creation.success_rate
keo.external.mastercard.availability
keo.external.mastercard.latency_p99
```