# Runbook: Incidente de Auditoria (PCI-DSS)

## Severidade
**SEV-2** (Alto)

## Sintomas
- Pico de `eventType=PAN_ACCESS` por ator
- Taxa de `outcome=DENIED` elevada em `audit_events`
- Alerta de anomalia de acesso a PAN

## Diagnóstico
1. Consultar `audit_events` filtrando `panTouched=true` e `createdAt` recente
2. Agrupar por `actor.id` para identificar origem
3. Verificar se há `ROLE_CHANGE` recente não autorizado
4. Correlacionar com deploys recentes (GitHub)

## Ações
- Revogar credenciais do ator suspeito
- Bloquear acesso temporário se necessário
- Notificar time de segurança e compliance
- Preservar logs (retenção 7 anos PCI-DSS)

## Análise no Datadog

### Métricas-chave
- `keo.pan.access.anomaly`
- `keo.credit.limit.change.audit`
- `keo.waf.blocked_requests`

### Queries
```
# Acesso anômalo a PAN
avg(last_15m):sum:keo.pan.access.anomaly{*}.as_rate()

# Audit de mudança de limite de crédito
avg(last_15m):sum:keo.credit.limit.change.audit{*}.as_rate()

# Bloqueios de WAF
avg(last_15m):sum:keo.waf.blocked_requests{*}.as_rate()
```

### Dashboards
- Dashboard de Transações (`docs/dashboards/dashboards.md` §1) — Volume

### Traces e Logs
- Logs Explorer → filtrar `@eventType:PAN_ACCESS` ou `panTouched:true` nas últimas 24h
- Logs Explorer → `service:credit-service` filtrar `@eventType:CREDIT_LIMIT_CHANGE`
- MongoDB: consultar collection `audit_events` filtrando `panTouched=true` e `createdAt` recente

### Interpretação
- Pico de `PAN_ACCESS` por ator → possível comprometimento de credencial
- Taxa de `outcome=DENIED` elevada → tentativas de acesso não autorizado
- `CREDIT_LIMIT_CHANGE` sem justificativa → mudança não autorizada

### Correlação
- Verificar `ROLE_CHANGE` recente não autorizado
- Correlacionar com deploys recentes (GitHub integration)