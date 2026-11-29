# Keo Capital SRE — Scripts de Automação (scripts/)

> Diretório reservado para scripts de automação. Atualmente vazio. Visão geral no [README raiz](../README.md).

## Localização no repositório

- `scripts/` — automação e utilitários do projeto (atualmente sem arquivos).

## Convenções

- Scripts executáveis devem ter shebang (`#!/usr/bin/env bash`) e permissão de execução (`chmod +x`).
- Naming: `kebab-case.sh` (ex.: `seed-mongo.sh`, `run-smoke.sh`).
- Scripts de injeção de falha local vivem em `infra/chaos/scripts/`, não aqui.
- Documentar uso no cabeçalho do script e, quando aplicável, adicionar alvo no `Makefile` (raiz).
- Evitar segredos hardcoded; usar variáveis de ambiente (`.env`).
- Preferir scripts idempotentes e com `set -euo pipefail`.

## Referências

- [README raiz](../README.md)
- [Makefile](../Makefile) — alvos de build, testes, terraform e chaos.
- [infra/README.md](../infra/README.md) — infraestrutura e chaos.