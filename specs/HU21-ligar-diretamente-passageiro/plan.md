# Implementation Plan: HU21 — Ligar diretamente para o passageiro

**Branch**: `HU21-ligar-diretamente-passageiro` | **Date**: 2026-09-09 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `mile_bag_documentacao/specs/HU21-ligar-diretamente-passageiro/spec.md`

## Summary

Botão de ligação direta (link `tel:`) na tela da entrega, usando o telefone já capturado no BDO. Sem back-end novo — feature inteiramente de front-end.

## Technical Context

Stack completa em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md). Específico desta HU:

- **Back-end** (`mile_bag_api`): nenhuma mudança. O telefone já é retornado pelo detalhe da entrega (`GET /api/v1/entregas/{entregaId}/detalhe`, contrato de HU19) — esta HU só passa a exibi-lo como link.
- **Front-end** (`mile_bag_app`, PWA motorista): um componente simples que renderiza `<a href="tel:{telefone}">`, condicionado à presença do telefone. Fica em `features/motorista/mensageria/`, mesmo local usado pela conversa de HU18 (RI15, `../HU18-trocar-mensagens-passageiro/plan.md`).
- Nenhuma dependência técnica nova.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates detalhados no plano-mãe. Para esta HU:

| Gate | Avaliação |
|---|---|
| Simplicidade antes de generalidade | PASS — nenhuma entidade, endpoint ou serviço novo; reaproveita dado já capturado (RD02) e um link `tel:` nativo do navegador |
| Interface do motorista otimizada para campo (RI02) | PASS — ação de um toque, sem tela intermediária |

Nenhuma violação. Complexity Tracking não se aplica.

## Project Structure

### Documentation (this feature)

```text
mile_bag_documentacao/specs/HU21-ligar-diretamente-passageiro/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── contracts/
└── quickstart.md
```

### Source Code (trechos relevantes a esta HU)

```text
mile_bag_app/src/features/motorista/mensageria/
└── components/BotaoLigar.tsx     # link tel:, condicionado à presença de telefone (RD02)
```

**Structure Decision**: Sem mudança no back-end. No front-end, o componente entra em `features/motorista/mensageria/` — pasta compartilhada com a conversa de HU18, seguindo a regra de posicionamento de RI15 ("mesmo local"). Qualquer uma das duas HUs pode criar a pasta primeiro, dependendo da ordem de implementação.
