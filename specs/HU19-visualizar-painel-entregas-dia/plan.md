# Implementation Plan: HU19 — Visualizar o painel de entregas do dia

**Branch**: `HU19-visualizar-painel-entregas-dia` | **Date**: 2026-09-09 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `mile_bag_documentacao/specs/HU19-visualizar-painel-entregas-dia/spec.md`

## Summary

Tela inicial do app do motorista, com duas listas: (a) BDOs confirmados ainda sem motorista responsável, disponíveis para autoatribuição de um toque (inclui os recebidos automaticamente por e-mail, RF21); e (b) entregas já autoatribuídas ao motorista ainda pendentes, com contador, navegação para o detalhe de cada uma e retorno automático após cada baixa. Read model sobre entidades já existentes (BDO, Entrega, BagagemCarona, Trajeto) — não introduz persistência própria.

## Technical Context

Stack completa em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md). Específico desta HU:

- **Back-end** (`mile_bag_api`): sem pacote novo — implementado como dois novos endpoints de leitura dentro de `business/entrega` (mesmo pacote de HU02), já que ambos são consultas agregadas sobre entidades já existentes (`Entrega`, `BDO`), sem nova regra de negócio ou persistência. Evita criar um pacote `business/painel` só para leituras (princípio de simplicidade, `CONSTITUTION.md` §2.3).
- **Front-end** (`mile_bag_app`, PWA motorista): nova feature `motorista/painel-entregas`, que passa a ser a tela inicial pós-login do app do motorista (antes disso, HU01/HU02 eram acessadas diretamente), agora com as duas listas.
- Nenhuma dependência técnica nova.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates detalhados no plano-mãe. Para esta HU:

| Gate | Avaliação |
|---|---|
| Simplicidade antes de generalidade | PASS — read model sobre dados já existentes, sem entidade ou pacote novo; sem otimização de ordem entre entregas (FR-005, não conflita com RN12) |
| Separação `core`/`business` (backend) | PASS — consulta fica em `business/entrega`, sem lógica no `core` |
| Isolamento entre tenants (RNF01) | PASS — reaproveita o mesmo isolamento por RLS já aplicado a `Entrega` |

Nenhuma violação. Complexity Tracking não se aplica.

## Project Structure

### Documentation (this feature)

```text
mile_bag_documentacao/specs/HU19-visualizar-painel-entregas-dia/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── contracts/
└── quickstart.md
```

### Source Code (trechos relevantes a esta HU)

```text
mile_bag_api/src/main/java/com/marillia/milebag/business/entrega/
├── controller/     # endpoints GET /api/v1/motorista/painel-entregas e GET /api/v1/motorista/bdos-disponiveis
├── service/        # PainelEntregasService — agrega Entrega + BagagemCarona + Trajeto; BdosDisponiveisService — consulta BDOs sem Entrega
└── repository/     # consulta adicional em EntregaRepository (filtro por status pendente); consulta em BdoRepository (BDOs sem entrega associada)

mile_bag_app/src/features/motorista/painel-entregas/
├── components/     # PainelEntregas.tsx (as duas listas + contador), ListaBdosDisponiveis.tsx, DetalheEntrega.tsx
├── hooks/
├── services/
└── types/
```

**Structure Decision**: Sem novo domínio de back-end — as duas leituras agregadas ficam dentro de `business/entrega`, reaproveitando o repositório já existente de `Entrega` (HU02) e o `BdoRepository` já existente de `business/bdo` (HU01/HU02). No front-end, nova feature `painel-entregas`, que passa a ser a tela inicial do motorista, exibindo as duas listas, e precedendo a navegação para `captura-bdo` (HU01) e `rota`/`comprovante-entrega`/`ocorrencia` (HU03–HU07) a partir de cada entrega da lista.
