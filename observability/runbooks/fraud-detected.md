# Runbook: Alerta de Fraude Detectada

## Severidade
**SEV-2** (Alto)

## Sintomas
- Alerta: `keo.fraud.suspicious_transaction_rate > 5%`
- Múltiplas tentativas de autorização falhadas do mesmo cliente
- Padrões anômalos de transação

## Impacto
- Possível fraude em andamento
- Risco financeiro
- Necessidade de bloqueio de conta

## Diagnóstico

### 1. Verificar padrão de transação
- [ ] Identificar cliente(s) afetado(s)
- [ ] Verificar histórico de transações
- [ ] Verificar geolocalização das transações
- [ ] Verificar se há múltiplos cartões do mesmo cliente

### 2. Verificar logs de segurança
- [ ] Verificar logs de acesso
- [ ] Verificar tentativas de autenticação
- [ ] Verificar mudanças recentes na conta

## Ações de Mitigação

### Imediato
1. Bloquear cliente temporariamente
2. Notificar time de segurança
3. Preservar logs para investigação

### Após investigação
1. Se fraude confirmada: bloquear permanentemente
2. Se falso positivo: desbloquear e ajustar regras
3. Atualizar regras de fraud detection

## Escalonamento

| Tempo | Ação |
|---|---|
| 0-5 min | SRE on-call + Security investigam |
| 5-15 min | Escalar para Head of Technology |
| 15+ min | Ativar procedimento de fraude |

## Comunicação

- **Slack**: #alerts-security
- **Time de segurança**: Notificar imediatamente

## Análise no Datadog

### Métricas-chave
- `keo.fraud.suspicious_transaction_rate`
- `keo.payments.authorization.success_rate`, `volume`

### Queries
```
# Taxa de transações suspeitas
avg(last_15m):avg:keo.fraud.suspicious_transaction_rate{*}

# Volume de autorizações (para contexto)
sum(last_15m):sum:keo.payments.authorization.volume{*}

# Taxa de sucesso de autorização
avg(last_15m):avg:keo.payments.authorization.success_rate{*}

# Bloqueios de WAF (se aplicável)
avg(last_15m):sum:keo.waf.blocked_requests{*}.as_rate()
```

### Dashboards
- Dashboard de Transações (`docs/dashboards/dashboards.md` §1) — Volume, Success Rate
- Dashboard de Dependências Externas (`docs/dashboards/dashboards.md` §8)

### Traces e Logs
- Datadog APM → `service:payment-api`, `env:prod` → traces de autorização por cliente
- Logs Explorer → `service:payment-api status:error` nas últimas 15 min
- Filtrar por `client_id` ou `customer_id` suspeito
- Logs de segurança → `@eventType:PAN_ACCESS` ou tentativas de autenticação

### Interpretação
- Taxa de transações suspeitas > 5% + múltiplas tentativas do mesmo cliente → possível fraude
- Pico de volume + taxa de sucesso baixa → retry storm ou ataque
- Bloqueios de WAF altos + fraude alta → ataque coordenado

### Correlação
- Verificar padrões de geolocalização
- Verificar múltiplos cartões do mesmo cliente
- Verificar mudanças recentes na conta

## Métricas a Monitorar Durante Incidente:

```
keo.fraud.suspicious_transaction_rate
keo.payments.authorization.success_rate
keo.payments.authorization.volume
```