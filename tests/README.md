# Keo Capital SRE — Testes (tests/)

> Testes de performance (k6) da Keo Capital. Visão geral no [README raiz](../README.md).

## Localização no repositório

- `performance/` — scripts k6 de carga e stress.

## Árvore

```
tests/
└── performance/
    ├── README.md            # instruções detalhadas
    └── authorization.js     # cenário de autorização de cartão
```

## Performance (k6)

Testes de carga usando [k6](https://k6.io).

### Pré-requisitos

- k6 instalado
- Stack local rodando (`make up`)

### Executar

```bash
# via Makefile
make perf

# ou diretamente
k6 run tests/performance/authorization.js
```

### Configuração

- `BASE_URL`: URL do payment-api (default `http://localhost:8080`).

```bash
BASE_URL=http://localhost:8080 k6 run tests/performance/authorization.js
```

### Thresholds

- Latência P99 < 300ms
- Taxa de erro < 0.5%

Detalhes adicionais em [`performance/README.md`](performance/README.md).

## Referências

- [README raiz](../README.md)
- [apps/README.md](../apps/README.md) — serviços e portas.