---

description: "Task list for HU21 — Ligar diretamente para o passageiro"
---

# Tasks: HU21 — Ligar diretamente para o passageiro

**Input**: Design documents from `mile_bag_documentacao/specs/HU21-ligar-diretamente-passageiro/`

**Prerequisites**: plan.md, spec.md, data-model.md, contracts/ligacao.md, research.md, quickstart.md. Depende de HU01 (telefone capturado no BDO) e HU19 (endpoint de detalhe da entrega) já implementadas.

**Tests**: Não solicitados no spec desta HU — nenhuma tarefa de teste incluída.

**Organization**: Esta HU tem uma única User Story (US1, P1) — todas as tarefas de implementação carregam o rótulo `[US1]`.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Pode rodar em paralelo (arquivos diferentes, sem dependência de tarefa incompleta)
- **[US1]**: Tarefa da User Story 1 (única história desta HU)
- Caminhos de arquivo exatos incluídos em cada descrição

---

## Phase 1: Setup

**Purpose**: Estrutura inicial da feature de front-end (sem mudança no back-end — ver `plan.md`)

- [ ] T001 Criar (ou reaproveitar, se já criada por HU18) a pasta `components/` em `mile_bag_app/src/features/motorista/mensageria/` — feature compartilhada com a conversa de HU18 (RI15) — **pendente**: `mile_bag_app` (front-end real) ainda não tem nenhuma tela de HU19 (painel/detalhe de entrega), então não há onde integrar este componente ainda; ver nota de status ao final do arquivo

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Nenhuma — esta HU não tem pré-requisito bloqueante além do endpoint já existente de HU19

**Checkpoint**: Fundação pronta — a User Story 1 pode ser implementada diretamente após o Setup

---

## Phase 3: User Story 1 - Ligar para o passageiro a partir da tela da entrega (Priority: P1) 🎯 MVP

**Goal**: O motorista vê e aciona uma opção de ligação direta ao passageiro, quando houver telefone capturado.

**Independent Test**: Abrir a tela de uma entrega com telefone capturado e confirmar que a opção aparece e inicia a discagem; abrir uma sem telefone e confirmar que a opção não aparece.

### Implementation for User Story 1

- [ ] T002 [US1] Implementar `BotaoLigar.tsx` em `mile_bag_app/src/features/motorista/mensageria/components/BotaoLigar.tsx`, renderizando `<a href="tel:{telefone}">` condicionado à presença do campo `telefone` (FR-001, FR-002, FR-003) — depende de T001 — **pendente** em `mile_bag_app`; equivalente já implementado e validado em `mile_bag_prototipo/src/pages/motorista/Conversa.tsx` (link inline, não um componente próprio — prototipo não separa em `components/`)
- [ ] T003 [US1] Integrar `BotaoLigar.tsx` à tela de detalhe da entrega (`DetalheEntrega.tsx`, HU19, `mile_bag_app/src/features/motorista/painel-entregas/components/DetalheEntrega.tsx`), passando o campo `telefone` já retornado por `GET /api/v1/entregas/{entregaId}/detalhe` (FR-004) — depende de T002 — **pendente** em `mile_bag_app`; no protótipo a opção fica na tela de Conversa (RI15), mesmo posicionamento pedido

**Checkpoint**: A User Story 1 está funcional e testável de forma independente

---

## Phase Final: Polish & Cross-Cutting Concerns

- [ ] T004 Executar a validação de `quickstart.md` desta HU (`mile_bag_documentacao/specs/HU21-ligar-diretamente-passageiro/quickstart.md`)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: sem dependências — pode começar imediatamente
- **Foundational (Phase 2)**: vazia — não bloqueia nada além do Setup
- **User Story 1 (Phase 3)**: depende da conclusão do Setup e de HU01/HU19 já implementadas
- **Polish (Final Phase)**: depende da conclusão da User Story 1

### Within User Story 1

- Componente (T002) antes da integração na tela de detalhe (T003)

### Parallel Opportunities

- Nenhuma — HU pequena, com apenas duas tarefas de implementação sequenciais

---

## Implementation Strategy

### MVP (única User Story desta HU)

1. Completar Phase 1: Setup
2. Completar Phase 3: User Story 1 (Phase 2 vazia)
3. **Parar e validar**: rodar `quickstart.md` desta HU (requer HU01/HU19 já validadas)
4. Entregar/demonstrar

### Observação

Esta é a menor das três HUs geradas nesta sessão (HU19–HU21) — sem back-end novo, sem entidade nova, e independente de HU18. Pode ser implementada em qualquer ordem em relação a HU19/HU20, desde que HU19 (detalhe da entrega) já exista.

### Status (2026-09-23)

- **Back-end**: nada a fazer — o campo `telefone` já é retornado por `ItemPainelDetalheResponse` (HU19, `mile_bag_api/.../business/entrega/model/ItemPainelDetalheResponse.java`), previsto desde a implementação de HU19 justamente para esta HU. Esta HU não tem nenhuma tarefa de back-end na lista acima.
- **Protótipo** (`mile_bag_prototipo`): T002/T003 têm equivalente funcional já implementado e testado em navegador na tela de Conversa (`src/pages/motorista/Conversa.tsx`), como parte do trabalho de repaginação de HU18 (WhatsApp → Telegram) — FR-001 a FR-004 e RI15 satisfeitos.
- **Front-end real** (`mile_bag_app`): T001–T004 seguem pendentes — bloqueadas não por esta HU, mas pela ausência de qualquer tela de HU19 (painel/detalhe de entrega) em `mile_bag_app`, que ainda só tem a feature de HU01 (`captura-bdo`). Implementar HU21 em `mile_bag_app` exige primeiro construir a tela de detalhe de HU19 — escopo bem maior que esta HU isolada.

---

## Notes

- `[P]` = arquivos diferentes, sem dependências entre si
- `[US1]` mapeia a tarefa à única história desta HU, para rastreabilidade
- Sem tarefas de teste (não solicitadas no spec desta HU)
- Fazer commit após cada tarefa ou grupo lógico de tarefas
