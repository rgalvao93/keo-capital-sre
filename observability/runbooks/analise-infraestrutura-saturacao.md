# Runbook: Análise — Saturação de Infraestrutura e Capacity Planning

## Severidade
**N/A (analítico)** — Monitoramento contínuo de infraestrutura

## Objetivo
Analisar métricas de infraestrutura (CPU, memória, disco, rede) no Datadog para detectar saturação, planejar capacidade e correlacionar com degradação de aplicação.

## Quando usar
- Monitores de infraestrutura disparados (CPU, memória, disco, host availability, error rate 5xx)
- Planejamento de capacidade (mensal/trimestral)
- Investigação de degradação de latência/erro com suspeita de recurso

## Métricas-chave
- `system.cpu.user`, `system.cpu.system`
- `system.mem.used`, `system.mem.total`
- `system.disk.used`, `system.disk.total`
- `system.uptime`
- `http.requests{status:5xx}`
- `trace.http.request.duration{service:service-mesh}`

## Passos de análise no Datadog

### 1. Abrir o Dashboard de Infraestrutura
- Dashboard "Infrastructure Health" (`docs/dashboards/dashboards.md` §2): CPU, memória, disco, rede, host availability, error rate 5xx.
- Filtrar por `env:prod` e `service:*`/`host:*`.

### 2. Avaliar CPU
- CPU P95 > 80% (threshold): risco de throttling e aumento de latência.
- Verificar se é constante (capacity) ou pico (carga transitória).
- Correlacionar com volume de transações (CPU escala com carga?).

### 3. Avaliar memória
- Memória P95 > 85%: risco de OOMKilled e restart de pods.
- Verificar tendência (memory leak) vs plateau.
- Verificar GC (JVM): pausas de GC podem causar latência.

### 4. Avaliar disco
- Disco > 90%: risco de falha de escrita (MongoDB, logs).
- Verificar taxa de crescimento e projeção de esgotamento.

### 5. Avaliar rede
- Latência inter-serviço (`network-latency-inter-service`): aumento pode indicar congestionamento ou problema de service mesh.
- Verificar erros de conexão e timeouts.

### 6. Avaliar host availability
- `system.uptime` < esperado: host reiniciou ou agent parou de reportar.
- Verificar se há `No Data` em métricas (possível problema de coleta).

### 7. Correlacionar com aplicação
- CPU/memória alta + latência alta + erros → saturação de recurso.
- CPU/memória normal + latência alta → problema de código/dependência, não de recurso.

## Interpretação dos resultados
- CPU alta sustentada com volume normal → possível ineficiência de código ou GC.
- Memória crescente sem estabilizar → memory leak.
- Disco crescendo linearmente → planejar expansão ou limpeza de logs/retention.
- Host availability com gaps → problema de agent/infra, não de aplicação.

## Ações recomendadas
- Saturação confirmada: escalar pods/recursos, otimizar código, revisar limits.
- Memory leak: profiling (Datadog Profiler), reiniciar pods como mitigação.
- Disco: limpar logs antigos, aumentar volume, revisar retention.
- Planejamento: registrar projeção e abrir issue de capacity.

## Runbooks vinculados
- `payment-service-unavailable.md` (OOMKilled, CrashLoopBackOff)
- `analise-triagem-alerta.md`

## Exemplos de query
```
# CPU P95 por serviço
avg(last_1h):p95:system.cpu.user{env:prod} by {service}

# Memória utilizada (%)
avg(last_1h):(avg:system.mem.used{env:prod} / avg:system.mem.total{env:prod}) * 100

# Disco utilizado (%)
avg(last_1h):(avg:system.disk.used{env:prod} / avg:system.disk.total{env:prod}) * 100

# Host availability
avg(last_5m):avg:system.uptime{env:prod}

# Taxa de erro 5xx
avg(last_5m):sum:http.requests{status:5xx,env:prod}.as_rate()

# Latência inter-serviço
avg(last_5m):p99:trace.http.request.duration{service:service-mesh,env:prod}
```

## Tags relevantes
`env`, `region`, `service`, `team`, `host`
