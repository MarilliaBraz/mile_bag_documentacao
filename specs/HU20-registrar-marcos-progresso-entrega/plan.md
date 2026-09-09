# Implementation Plan: HU20 — Registrar marcos de progresso da entrega em campo

**Branch**: `HU20-registrar-marcos-progresso-entrega` | **Date**: 2026-09-09 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `mile_bag_documentacao/specs/HU20-registrar-marcos-progresso-entrega/spec.md`

## Summary

Dois botões de um toque ("Estou a caminho", "Cheguei") que registram `CheckpointGps` já modelados em HU04, sem bloquear o fluxo de encerramento da entrega, e disparam notificação automática ao passageiro via HU18 quando houver contato disponível.

## Technical Context

Stack completa em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md). Específico desta HU:

- **Back-end** (`mile_bag_api`): sem entidade nova nem endpoint novo para o registro do marco em si — reaproveita `POST /api/v1/entregas/{entregaId}/viagem/checkpoints` (`business/viagem`, HU04). O único código novo desta HU é o *hook* de notificação: `ViagemService.registrarCheckpoint` (HU04) passa a chamar `MensagemService.notificarAutomatica(entregaId, tipoEvento)` quando `tipo` for `a_caminho` ou `chegada` — interface definida aqui, implementação plena depende de HU18.
- **Front-end** (`mile_bag_app`, PWA motorista): dois botões na tela de rota/viagem já existente (HU03/HU04), reaproveitando o mesmo componente de tela — não é uma tela nova.
- Nenhuma dependência técnica nova.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates detalhados no plano-mãe. Para esta HU:

| Gate | Avaliação |
|---|---|
| Simplicidade antes de generalidade | PASS — reaproveita `CheckpointGps`/endpoint já existentes de HU04; nenhuma entidade nova |
| Interface do motorista otimizada para campo (RI02) | PASS — cada marco é uma ação de um toque (RI14), sem tela intermediária |
| Confiabilidade e rastreabilidade dos dados | PASS — cada marco é um `CheckpointGps` append-only (mesmo mecanismo de HU04), nunca editado |

Nenhuma violação. Complexity Tracking não se aplica.

**Nota de dependência (não bloqueante para o registro do marco)**: o disparo de notificação (FR-005) depende da implementação real de `MensagemService`, fornecida por HU18 (`../HU18-trocar-mensagens-passageiro/`, com ciclo spec-kit já gerado) — até essa integração ser concluída (`../HU18-trocar-mensagens-passageiro/tasks.md` T026), esta HU usa uma implementação no-op. Ver `research.md` e `tasks.md` para como esta HU foi estruturada para não ficar bloqueada nisso.

## Project Structure

### Documentation (this feature)

```text
mile_bag_documentacao/specs/HU20-registrar-marcos-progresso-entrega/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── contracts/
└── quickstart.md
```

### Source Code (trechos relevantes a esta HU)

```text
mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/
└── service/ViagemService.java     # método registrarCheckpoint (HU04) ganha o hook de notificação

mile_bag_app/src/features/motorista/rota/
└── components/MarcosProgresso.tsx  # botões "Estou a caminho" / "Cheguei", na mesma tela de HU04
```

**Structure Decision**: Nenhum pacote novo no back-end — a mudança fica inteiramente dentro de `business/viagem` (HU04), como uma extensão pontual de `registrarCheckpoint`. No front-end, os dois botões entram na mesma feature `motorista/rota` já usada por HU03/HU04, não uma feature própria — reflete que, para o motorista, isso é parte da mesma tela de execução da viagem.
