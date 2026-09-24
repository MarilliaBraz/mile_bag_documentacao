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

- [x] T001 Criar (ou reaproveitar, se já criada por HU18) a pasta `components/` em `mile_bag_app/src/features/motorista/mensageria/` — feature compartilhada com a conversa de HU18 (RI15) — criada por esta HU (HU18 ainda não tem front-end)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Nenhuma — esta HU não tem pré-requisito bloqueante além do endpoint já existente de HU19

**Checkpoint**: Fundação pronta — a User Story 1 pode ser implementada diretamente após o Setup

---

## Phase 3: User Story 1 - Ligar para o passageiro a partir da tela da entrega (Priority: P1) 🎯 MVP

**Goal**: O motorista vê e aciona uma opção de ligação direta ao passageiro, quando houver telefone capturado.

**Independent Test**: Abrir a tela de uma entrega com telefone capturado e confirmar que a opção aparece e inicia a discagem; abrir uma sem telefone e confirmar que a opção não aparece.

### Implementation for User Story 1

- [x] T002 [US1] Implementar `BotaoLigar.tsx` em `mile_bag_app/src/features/motorista/mensageria/components/BotaoLigar.tsx`, renderizando `<a href="tel:{telefone}">` condicionado à presença do campo `telefone` (FR-001, FR-002, FR-003) — depende de T001 — **desvio em relação ao protótipo**: sem telefone o componente não renderiza nada (FR-002/Acceptance Scenario 3); o protótipo mostrava um rótulo desabilitado no lugar, o que o spec não pede
- [x] T003 [US1] Integrar `BotaoLigar.tsx` à tela de detalhe da entrega (`DetalheEntrega.tsx`, HU19, `mile_bag_app/src/features/motorista/painel-entregas/components/DetalheEntrega.tsx`), passando o campo `telefone` já retornado por `GET /api/v1/entregas/{entregaId}/detalhe` (FR-004) — depende de T002 — fica numa seção "Contato com o passageiro", o mesmo espaço reservado à conversa de HU18 (RI15), que ainda não existe neste front-end

**Checkpoint**: A User Story 1 está funcional e testável de forma independente

---

## Phase Final: Polish & Cross-Cutting Concerns

- [x] T004 Executar a validação de `quickstart.md` desta HU (`mile_bag_documentacao/specs/HU21-ligar-diretamente-passageiro/quickstart.md`) — verificado no navegador com a resposta da API simulada (sem back-end rodando): com telefone capturado, o link sai como `tel:62999990000` (não-dígitos removidos); sem telefone, a opção não é exibida. A discagem em si depende do dispositivo e não é verificável no navegador de desenvolvimento (Edge Case do spec)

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

### Status (2026-09-24) — HU concluída

- **Back-end**: nada a fazer — o campo `telefone` já é retornado por `ItemPainelDetalheResponse` (HU19, `mile_bag_api/.../business/entrega/model/ItemPainelDetalheResponse.java`), previsto desde a implementação de HU19 justamente para esta HU. Esta HU não tem nenhuma tarefa de back-end na lista acima.
- **Protótipo** (`mile_bag_prototipo`): equivalente funcional implementado na tela de Conversa (`src/pages/motorista/Conversa.tsx`), como parte do trabalho de repaginação de HU18 (WhatsApp → Telegram).
- **Front-end real** (`mile_bag_app`): T001–T004 concluídas em 2026-09-24, logo após a tela de detalhe de HU19 passar a existir (era o que bloqueava esta HU).

---

## Notes

- `[P]` = arquivos diferentes, sem dependências entre si
- `[US1]` mapeia a tarefa à única história desta HU, para rastreabilidade
- Sem tarefas de teste (não solicitadas no spec desta HU)
- Fazer commit após cada tarefa ou grupo lógico de tarefas
