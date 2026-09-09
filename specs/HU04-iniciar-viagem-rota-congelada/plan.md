# Implementation Plan: HU04 — Iniciar a viagem e registrar o trajeto real

**Branch**: `HU04-iniciar-viagem-rota-congelada` | **Date**: 2026-08-20 | **Regenerated**: 2026-09-09 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `mile_bag_documentacao/specs/HU04-iniciar-viagem-rota-congelada/spec.md`

## Summary

Registro, ao longo da execução da viagem, do trajeto real percorrido pelo motorista — uma sequência de cálculos de rota (recalculáveis livremente, sem trava) e checkpoints de GPS (partida, marcos de progresso, comprovante/ocorrência), consolidada em quilometragem/pedágio/tempo finais apenas no encerramento da entrega, base exclusiva do cálculo de pagamento. Substitui o modelo anterior de snapshot único imutável gravado no início da viagem — ver nota de origem em `spec.md`. Quarta e última etapa do núcleo de execução da entrega antes do comprovante (HU06).

## Technical Context

Stack completa em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md). Específico desta HU:

- **Back-end** (`mile_bag_api`): pacote próprio `business/viagem` — decisão mantida: IRMÃO de `business/rota` (HU03), não aninhado sob `business/entrega`. Motivo: `Rota` (cálculo transitório, HU03) e `Trajeto` (histórico persistido, HU04) continuam sendo o "antes e depois" do mesmo conceito; `Trajeto` é consumido diretamente por outras features (ex.: HU12, fechamento) sem precisar navegar por `Entrega`. Diferente do modelo anterior, `Trajeto` não é mais um único *value object* imutável — é um agregado *append-only*: `CalculoRota` e `CheckpointGps` são criados e nunca editados, e só a consolidação final (no encerramento) escreve os campos agregados do `Trajeto`. Ver racionalidade atualizada em `../001-milebag-user-stories/research.md`, seção 7 ("Trajeto reconstruído da viagem").
- **Front-end** (`mile_bag_app`, PWA motorista): ação "iniciar viagem" na feature `motorista/rota`, encadeada à seleção feita em HU03; a mesma tela de rota permanece acessível durante toda a execução para recálculo (não é uma etapa que "fecha" ao iniciar a viagem).
- GPS embarcado no próprio app (não delega a app de navegação externo — RF03 revisado 2026-09-09): captura pontual em cada checkpoint, não rastreamento contínuo em segundo plano (limitação conhecida de PWA — ver research desta HU).
- Nenhuma decisão de stack nova; a exigência técnica central passa a ser a natureza *append-only* dos registros (nunca editar `CalculoRota`/`CheckpointGps` existentes) e a consolidação idempotente no encerramento.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates detalhados no plano-mãe. Para esta HU:

| Gate | Avaliação |
|---|---|
| Confiabilidade e rastreabilidade dos dados | PASS — cada `CalculoRota` e `CheckpointGps` é criado uma vez e nunca alterado (FR-004); a consolidação final é o único ponto de escrita agregada, e é sempre reconstituível a partir do histórico completo (FR-009), preservando o objetivo original do gate (`CONSTITUTION.md` §2.1) mesmo sem o snapshot único imutável do modelo anterior |
| Separação `core`/`business` (backend) | PASS — persistência do trajeto e sua consolidação ficam em `business/viagem`, sem lógica de negócio em `core` |

Nenhuma violação. Complexity Tracking não se aplica.

## Project Structure

### Documentation (this feature)

```text
mile_bag_documentacao/specs/HU04-iniciar-viagem-rota-congelada/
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
├── controller/     # endpoints de início de viagem, checkpoints e encerramento/consolidação
├── service/        # regra de acúmulo append-only, consolidação e comparação de divergência (RN14)
├── repository/
└── model/          # entidades Trajeto, CalculoRota, CheckpointGps

mile_bag_app/src/features/motorista/rota/
└── (ação "iniciar viagem" e "recalcular rota", disponível durante toda a execução; GPS embarcado)
```

**Structure Decision**: O trajeto é modelado como agregado próprio (`Trajeto` + `CalculoRota` + `CheckpointGps`), separado da Proposta de Rota transitória de HU03, mantendo a fronteira clara entre "cálculo pontual" (HU03) e "histórico acumulado da execução" (HU04) — agora sem a trava de imutabilidade prévia, substituída pela natureza append-only dos registros individuais e pela consolidação única no encerramento.
