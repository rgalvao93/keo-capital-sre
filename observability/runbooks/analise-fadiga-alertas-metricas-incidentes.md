# Runbook: Análise — Fadiga de Alertas e Métricas de Incidentes (MTTR/MTTD)

## Severidade
**N/A (analítico)** — Metamonitoramento e melhoria contínua

## Objetivo
Analisar métricas de gestão de incidentes (MTTR, MTTD, fadiga de alertas) para reduzir ruído, melhorar detecção e acelerar resolução, mantendo a efetividade do on-call.

## Quando usar
- Revisão periódica de alertas (mensal/trimestral)
- Meta de fadiga de alertas ultrapassada (`keo.alerts.false_positive_rate > 10%`)
- MTTR/MTTD acima das metas
- Pós-mortem com foco em processo

## Métricas-chave
- `keo.incidents.mttr{severity:sev1}`
- `keo.incidents.mttd`
- `keo.alerts.false_positive_rate`
- `keo.incidents.count{severity}`
- `keo.incidents.count{service}`

## Metas (referência)
| Métrica | Meta |
|---|---|
| MTTR (SEV-1) | < 30 min |
| MTTD | < 5 min |
| Fadiga de alertas (falsos positivos) | < 10% |
| MTBF | > 30 dias |

## Passos de análise no Datadog

### 1. Abrir o Dashboard de Incidentes
- Dashboard "Incident Management" (`docs/dashboards/dashboards.md` §4): MTTR (SEV-1), MTTD, incidentes por severidade, incidentes por serviço, alertas abertos, fadiga de alertas.
- Filtrar por `team:*` e `severity:*`.

### 2. Analisar fadiga de alertas
- `keo.alerts.false_positive_rate > 0.1`: mais de 10% dos alertas são falsos positivos.
- Identificar quais monitores têm maior taxa de falso positivo.
- Causas comuns: thresholds muito sensíveis, métricas com sazonalidade não considerada, monitors em `env:dev`.

### 3. Analisar MTTD
- MTTD > 5 min: detecção lenta → revisar cobertura de monitors, integrações (PagerDuty/Slack).
- Verificar se há incidentes detectados por cliente antes do monitor (gap de monitoramento).

### 4. Analisar MTTR (SEV-1)
- MTTR > 30 min: resolução lenta → revisar runbooks, escalonamento, disponibilidade de on-call.
- Identificar gargalos: triagem, diagnóstico, mitigação, comunicação.

### 5. Analisar distribuição de incidentes
- Incidentes por severidade: excesso de SEV-1/SEV-2 pode indicar thresholds ruins ou problemas sistêmicos.
- Incidentes por serviço: identificar serviços mais problemáticos (candidatos a melhoria/refatoração).

### 6. Correlacionar com mudanças
- Verificar se incidentes se concentram após deploys (correlação deploy-incidente).
- Verificar se há padrão temporal (horário, dia da semana).

## Interpretação dos resultados
- Fadiga alta + MTTD baixo → alertas sensíveis demais, mas detecção rápida (ajustar thresholds).
- Fadiga baixa + MTTD alto → alertas bem calibrados, mas gaps de cobertura (adicionar monitors).
- MTTR alto com triagem rápida → problema de diagnóstico/mitigação (melhorar runbooks).
- Concentração de incidentes em um serviço → dívida técnica ou dependência instável.

## Ações recomendadas
- Fadiga alta: revisar thresholds, consolidar monitors redundantes, adicionar `recovery` thresholds.
- MTTD alto: adicionar monitors, melhorar integrações, revisar cobertura de synthetics.
- MTTR alto: atualizar runbooks, treinar on-call, automatizar mitigação.
- Incidentes recorrentes: abrir iniciativas de melhoria, revisar arquitetura.

## Runbooks vinculados
- Todos os runbooks de resposta a incidentes em `observability/runbooks/`
- `docs/incident-management.md` — processo e métricas de incidentes

## Exemplos de query
```
# MTTR SEV-1
avg(last_30d):avg:keo.incidents.mttr{severity:sev1}

# MTTD
avg(last_30d):avg:keo.incidents.mttd

# Taxa de falso positivo
avg(last_30d):avg:keo.alerts.false_positive_rate

# Incidentes por severidade
sum(last_30d):sum:keo.incidents.count{*} by {severity}

# Incidentes por serviço
sum(last_30d):sum:keo.incidents.count{*} by {service}

# Alertas ativos (Datadog)
# Monitors → Triggered (filtrar por env:prod)
```

## Tags relevantes
`env`, `service`, `team`, `severity`
