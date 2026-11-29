# Runbook: Análise — Segurança e Compliance (PCI-DSS, Fraude, WAF)

## Severidade
**N/A (analítico)** — Monitoramento contínuo de segurança

## Objetivo
Analisar eventos de segurança e compliance no Datadog (PAN access, fraude, WAF, audit de limite de crédito) para detectar anomalias, investigar incidentes e manter conformidade PCI-DSS/LGPD.

## Quando usar
- Monitores de segurança disparados (`pan-access-anomaly`, `fraud-detection`, `waf-blocked-requests`, `credit-limit-change-audit`)
- Investigação de suspeita de fraude ou violação de dados
- Auditoria periódica de compliance
- Revisão de regras de WAF/fraude

## Métricas-chave
- `keo.waf.blocked_requests`
- `keo.fraud.suspicious_transaction_rate`
- `keo.pan.access.anomaly`
- `keo.credit.limit.change.audit`
- `keo.payments.authorization.volume`

## Passos de análise no Datadog

### 1. Triar o alerta de segurança
- Verificar qual monitor disparou e a severidade (security monitors geralmente SEV-1/SEV-2).
- Identificar `service`, `env`, `region` afetados via tags.

### 2. Análise de PAN access (acesso a dados de cartão)
- Logs Explorer → `service:payment-api` (ou serviço relevante) → filtrar `panTouched:true` ou `eventType:PAN_ACCESS`.
- Agrupar por `actor.id` / `user.id`: identificar origem do acesso.
- Verificar se há `ROLE_CHANGE` recente não autorizado.
- Correlacionar com deploys recentes (GitHub integration).

### 3. Análise de fraude
- Dashboard de transações: volume por cliente/região, padrões anômalos.
- Verificar `keo.fraud.suspicious_transaction_rate`: múltiplas tentativas falhadas do mesmo cliente, geolocalização inconsistente, múltiplos cartões.
- Verificar taxa de rejeição de autorização e tentativas de força bruta.

### 4. Análise de WAF
- `keo.waf.blocked_requests > 10/s`: verificar IPs de origem, países, padrões de ataque (SQLi, XSS, etc.).
- Verificar se bloqueios são legítimos (falsos positivos) ou ataques reais.
- Consultar logs do WAF para detalhes de regra disparada.

### 5. Análise de audit de limite de crédito
- `audit_events` com `eventType=CREDIT_LIMIT_CHANGE`: verificar ator, valor anterior/novo, justificativa.
- Identificar mudanças não autorizadas ou anômalas.

### 6. Correlação e escopo
- Verificar se há exfiltração de dados (volume de saída anômalo).
- Verificar acesso a sistemas de armazenamento (MongoDB, Redis).
- Preservar evidências (logs, snapshots) conforme PCI-DSS (retenção 7 anos).

## Interpretação dos resultados
- PAN access por ator único com volume alto → possível comprometimento de credencial.
- Fraude concentrada em poucos clientes → conta comprometida.
- WAF com picos de um único IP/país → ataque direcionado.
- Audit de limite sem justificativa → mudança não autorizada.

## Ações recomendadas
- Imediato: bloquear acesso suspeito, isolar sistemas, preservar evidências.
- Investigação: identificar vetor de ataque, escopo de dados afetados.
- Compliance: notificar time de segurança/compliance, autoridades se necessário.
- Pós-incidente: atualizar regras, fortalecer controles, post-mortem.

## Runbooks vinculados
- `pci-dss-security-incident.md` (SEV-1)
- `pci-dss-audit-incident.md` (SEV-2)
- `fraud-detected.md`

## Exemplos de query
```
# Bloqueios de WAF
avg(last_5m):sum:keo.waf.blocked_requests{*}.as_rate()

# Taxa de transações suspeitas
avg(last_5m):avg:keo.fraud.suspicious_transaction_rate{*}

# Acesso anômalo a PAN
avg(last_5m):sum:keo.pan.access.anomaly{*}.as_rate()

# Audit de mudança de limite de crédito
avg(last_5m):sum:keo.credit.limit.change.audit{*}.as_rate()

# Logs de PAN access (Logs Explorer)
service:payment-api env:prod @eventType:PAN_ACCESS

# Logs de WAF bloqueado
service:waf env:prod status:blocked
```

## Tags relevantes
`env`, `region`, `service`, `team`, `compliance`, `severity`
