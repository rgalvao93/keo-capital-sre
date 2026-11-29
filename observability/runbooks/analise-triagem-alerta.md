# Runbook: Análise — Triagem de Alerta Disparado

## Severidade
**N/A (analítico)** — Aplicável a alertas de qualquer severidade (SEV-1 a SEV-4)

## Objetivo
Decidir, a partir de um monitor disparado no Datadog, se o alerta é um incidente real, um falso positivo ou uma degradação transitória, e qual a severidade/ação adequada. Evita escalonamento desnecessário (fadiga de alertas) e atraso em incidentes reais.

## Quando usar
- Qualquer monitor do Datadog dispara (Slack/PagerDuty)
- Alerta recorrente que precisa de triagem antes de escalar
- Revisão de alertas em plantão (on-call)

## Passos de análise no Datadog

### 1. Identificar o alerta e o escopo
- Abrir o monitor no Datadog (link na notificação) e anotar: nome, query, thresholds (warning/critical/recovery), tags (`service`, `team`, `product`, `env`, `region`).
- Confirmar o ambiente: alertas em `env:dev` geralmente são ruído de desenvolvimento; foco em `env:prod`/`env:staging`.

### 2. Verificar se é real (métrica vs threshold)
- Abrir o gráfico do monitor e comparar o valor atual com o threshold e com a linha de baseline (últimas 24h/7d).
- Checar se o alerta está em estado `Triggered` (sustentado) ou `Warn`/`No Data`.
- `No Data`: pode ser problema de coleta (agent/infra) — verificar `system.uptime` e status do Datadog Agent.

### 3. Correlacionar com contexto recente
- Verificar deploys recentes (GitHub/GitLab integration): houve mudança nas últimas 1-2h no serviço afetado?
- Verificar se outros monitores do mesmo serviço/time dispararam (correlação).
- Verificar se há manutenção programada ou chaos experiment ativo (`infra/chaos/`).

### 4. Verificar traces e logs
- Datadog APM → `service:<nome>` → traces recentes: aumento de erros/latência?
- Logs Explorer → `service:<nome> status:error` nas últimas 15 min: novos padrões de erro?
- Filtrar por `env:prod` e `region` afetada.

### 5. Decidir severidade e ação
- **Falso positivo / transitório**: documentar, ajustar threshold se recorrente, fechar alerta.
- **Degração real (SEV-3/4)**: investigar com runbook correspondente, sem escalar.
- **Incidente real (SEV-1/2)**: abrir canal `#incidents-<servico>`, seguir runbook de resposta, escalar conforme `docs/incident-management.md`.

## Interpretação dos resultados
- Alerta isolado + métrica voltando ao normal + sem traces de erro → provável falso positivo/transitório.
- Alerta sustentado + traces de erro + correlação com deploy → incidente real.
- Múltiplos alertas do mesmo serviço → degradação sistêmica, escalar.

## Ações recomendadas
- Falso positivo recorrente: revisar threshold/monitor (ver `analise-fadiga-alertas-metricas-incidentes.md`).
- Incidente real: seguir o runbook vinculado ao monitor (seção `## Runbook` do monitor).
- Sem runbook: escalar para SRE on-call.

## Runbooks vinculados
- Todos os runbooks em `observability/runbooks/` (um por cenário de incidente).
- `docs/incident-management.md` — processo de incidente e severidades.

## Exemplos de query
```
# Verificar taxa de erro recente do serviço
avg(last_15m):sum:trace.http.request.errors{service:payment-api,env:prod}.as_rate()

# Verificar latência P99
avg(last_15m):p99:trace.http.request.duration{service:payment-api,env:prod}

# Verificar se o agent está reportando (host availability)
avg(last_5m):avg:system.uptime{host:*}
```

## Tags relevantes
`env`, `region`, `service`, `team`, `product`, `severity`, `compliance`
