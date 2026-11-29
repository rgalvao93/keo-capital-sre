# Runbook: Análise — Throughput e Anomalia de Volume

## Severidade
**N/A (analítico)** — Monitoramento contínuo de volume/transações

## Objetivo
Detectar e analisar anomalias de volume (picos ou quedas abruptas) de transações, autorizações e disbursements, distinguindo problemas técnicos de variações de demanda legítimas.

## Quando usar
- Monitor de throughput/anomalia disparado (`payment-api-throughput-anomaly`, `transaction-volume-anomaly`)
- Queda ou pico inesperado de volume no dashboard de transações
- Investigação de incidente com impacto em volume

## Métricas-chave
- `keo.payments.authorization.volume`
- `keo.payments.authorization.success_rate`
- `keo.crossborder.transaction.volume{region}`
- `keo.working_capital.request.volume`
- `keo.working_capital.disbursement.volume{bank}`
- `keo.travel.transaction.volume`

## Passos de análise no Datadog

### 1. Confirmar a anomalia
- Dashboard de Transações (`docs/dashboards/dashboards.md` §1): widget "Volume de Transações" nas últimas 1h/6h/24h.
- Comparar com baseline da mesma hora/dia da semana (7d/30d).
- Verificar se a anomalia é global ou por `region`/`product`.

### 2. Classificar: pico vs queda
- **Pico**: possível ataque (fraude/DDoS), campanha de marketing, retry storm, ou replay de fila.
- **Queda**: possível indisponibilidade, problema de integração, mudança de tráfego upstream, ou feriado/evento.

### 3. Correlacionar com erros e latência
- Se queda de volume + aumento de erro → provável falha técnica (ver `analise-triagem-alerta.md`).
- Se queda de volume + latência normal + sem erros → provável mudança de demanda upstream (verificar clientes/integrações).
- Se pico + aumento de erro → retry storm ou ataque (ver `analise-seguranca-compliance.md`).

### 4. Verificar dependências
- Mastercard/banco/FX/KYC availability: queda de dependência externa pode causar queda de volume.
- Kafka lag: backlog pode indicar processamento atrasado.

### 5. Verificar traces
- Datadog APM → `service:payment-api` → traces recentes: distribuição de endpoints, erros, latência.
- Comparar throughput de traces com métrica de volume (devem ser consistentes).

## Interpretação dos resultados
- Volume zero + health check ok → problema upstream (clientes/integração) ou DNS.
- Volume zero + health check falhando → indisponibilidade do serviço (ver `payment-service-unavailable.md`).
- Pico seguido de queda → retry storm ou rate limit.
- Anomalia em uma região apenas → problema regional (rede/dependência).

## Ações recomendadas
- Queda técnica: seguir runbook de resposta do serviço afetado.
- Pico suspeito: acionar segurança (`analise-seguranca-compliance.md`).
- Variação legítima: documentar e ajustar baseline do monitor de anomalia.

## Runbooks vinculados
- `payment-service-unavailable.md`, `card-authorization-failure.md`
- `analise-triagem-alerta.md`, `analise-seguranca-compliance.md`

## Exemplos de query
```
# Volume de autorizações (últimos 15 min)
sum(last_15m):sum:keo.payments.authorization.volume{*}

# Volume por região
sum(last_15m):sum:keo.payments.authorization.volume{*} by {region}

# Volume por produto
sum(last_15m):sum:keo.payments.authorization.volume{*} by {product}

# Comparação com 7 dias atrás (anomalia)
avg(last_1h):sum:keo.payments.authorization.volume{*} - avg(last_1h):sum:keo.payments.authorization.volume{*}.rollup(avg, 604800)
```

## Tags relevantes
`env`, `region`, `product`, `service`, `team`
