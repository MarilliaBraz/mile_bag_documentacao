# Fase 1 — Modelo de Dados: HU20

**Feature**: [spec.md](./spec.md)

Esta HU não introduz nenhuma entidade nova. Reaproveita integralmente `CheckpointGps`, já modelada em `../HU04-iniciar-viagem-rota-congelada/data-model.md`:

| Campo | Uso nesta HU |
|---|---|
| `tipo` | `a_caminho` (FR-001) ou `chegada` (FR-002) |
| `lat`, `lng` | Capturados quando disponíveis; `ausente = true` não bloqueia o registro (mesma regra de HU04) |
| `dataHora` | Momento do toque do motorista |
| `trajetoId` | O trajeto em execução da entrega (HU04) |

**Efeito colateral (fora desta HU, dependência com HU18)**: cada `CheckpointGps` de tipo `a_caminho` ou `chegada` dispara `MensagemService.notificarAutomatica(entregaId, tipoEvento)`, produzindo um registro de `Mensagem` (RD14, entidade de HU18) com `autor = sistema`, `tipo = automática`. Esta HU não define nem persiste `Mensagem` — apenas a chama (ver `research.md`, item 2).

**Read model consumido por HU19**: o campo `marcoMaisRecente` do painel de entregas do dia (`../HU19-visualizar-painel-entregas-dia/data-model.md`) é resolvido como o `CheckpointGps` de `tipo IN (a_caminho, chegada)` com a maior `dataHora` de cada trajeto — não é um campo próprio armazenado, é derivado no momento da consulta.

**Nenhum relacionamento novo** — `CheckpointGps` já pertence a `Trajeto` (HU04).
