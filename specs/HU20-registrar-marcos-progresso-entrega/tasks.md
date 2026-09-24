---

description: "Task list for HU20 — Registrar marcos de progresso da entrega em campo"
---

# Tasks: HU20 — Registrar marcos de progresso da entrega em campo

**Input**: Design documents from `mile_bag_documentacao/specs/HU20-registrar-marcos-progresso-entrega/`

**Prerequisites**: plan.md, spec.md, data-model.md, contracts/marcos-api.md, research.md, quickstart.md. Depende de HU04 já implementada (`CheckpointGps` e o endpoint de checkpoints). A notificação automática (FR-005) depende de HU18 (`../HU18-trocar-mensagens-passageiro/`, com ciclo spec-kit gerado) estar implementada — ver T007 e T011.

**Tests**: Não solicitados no spec desta HU — nenhuma tarefa de teste incluída.

**Organization**: Esta HU tem uma única User Story (US1, P1) — todas as tarefas de implementação carregam o rótulo `[US1]`.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Pode rodar em paralelo (arquivos diferentes, sem dependência de tarefa incompleta)
- **[US1]**: Tarefa da User Story 1 (única história desta HU)
- Caminhos de arquivo exatos incluídos em cada descrição

---

## Phase 1: Setup

**Purpose**: Sem estrutura nova — esta HU estende arquivos já existentes de HU04

- [x] T001 Confirmar que HU04 está implementada e que `POST /api/v1/entregas/{entregaId}/viagem/checkpoints` aceita `tipo IN (a_caminho, chegada)` (já previsto no contrato de HU04) — nenhuma alteração de schema necessária — confirmado: `TipoCheckpoint` já incluía `A_CAMINHO`/`CHEGADA` desde a migração de HU04, exatamente como o comentário do enum já antecipava ("vem de HU19/HU20 ... nenhuma delas implementada ainda")

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Interface de notificação que bloqueia a User Story (mesmo que sua implementação plena dependa de HU18)

**⚠️ CRITICAL**: Nenhuma tarefa da Phase 3 pode começar antes desta fase estar completa

- [x] T002 Definir a interface `MensagemService` (método `notificarAutomatica(entregaId, tipoEvento)`) em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/MensagemService.java` — interface apenas; implementação concreta é responsabilidade de HU18 (ver `research.md`, item 2) — `tipoEvento` tipado como `TipoCheckpoint` (mesmo enum do checkpoint registrado), sem introduzir um enum próprio
- [x] T003 Implementar uma implementação vazia/no-op de `MensagemService` (ex.: `NoOpMensagemService`), injetada até que HU18 forneça a implementação real, em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/NoOpMensagemService.java`

**Checkpoint**: Fundação pronta — a User Story 1 pode ser implementada sem esperar HU18

---

## Phase 3: User Story 1 - Sinalizar que estou a caminho ou que cheguei ao endereço (Priority: P1) 🎯 MVP

**Goal**: O motorista registra "a caminho"/"chegada" com um toque, sem bloquear o encerramento da entrega, e o passageiro é notificado quando houver contato disponível.

**Independent Test**: Com uma viagem em execução, registrar os dois marcos e confirmar que aparecem no histórico do trajeto e no painel, sem impedir o registro do comprovante a qualquer momento.

### Implementation for User Story 1

- [x] T004 [US1] Alterar `ViagemService.registrarCheckpoint` (HU04, `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/ViagemService.java`) para chamar `MensagemService.notificarAutomatica(entregaId, tipoEvento)` quando `tipo` for `a_caminho` ou `chegada`, após persistir o `CheckpointGps` — depende de T002, T003
- [x] T005 [US1] Garantir que a chamada de T004 não bloqueia nem falha a resposta do endpoint quando `MensagemService` não tiver contato disponível ou estiver com a implementação no-op (T003) — depende de T004 — `try/catch` em torno da chamada, com log de aviso em falha; protegido no lado do chamador (`ViagemService`), não em cada implementação de `MensagemService`, para valer também quando a implementação real de HU18 existir
- [x] T006 [P] [US1] Implementar `MarcosProgresso.tsx` (botões "Estou a caminho" / "Cheguei", uma ação de um toque cada) em `mile_bag_app/src/features/motorista/rota/components/MarcosProgresso.tsx`, integrado à mesma tela de viagem de HU04 — **validado no navegador contra a API real (2026-09-24)**: os dois botões registram o marco e o checkpoint aparece na lista da viagem; sem GPS registra `(sem GPS)`. **desvio**: exige conexão (a sincronização offline, HU08, não tem evento de checkpoint) e o wrapper `obterPosicaoAtual` ganhou limite próprio de tempo — o `timeout` do navegador só conta após o prompt de permissão, então com o prompt aberto o botão travava em "Registrando…"
- [x] T007 [US1] Integrar `MarcosProgresso.tsx` ao serviço de API de viagem já existente (`viagemService.ts`, HU04), chamando `POST /api/v1/entregas/{entregaId}/viagem/checkpoints` com o `tipo` correspondente (depende de T006) — integrado em `TelaRota.tsx` (visível só com a viagem em execução) via `registrarCheckpoint` de `viagemService.ts`; `useRota` expõe `recarregarTrajeto` para atualizar a lista após o marco
- [x] T008 [US1] Estender `PainelEntregasService.consultarPainel` (HU19, `mile_bag_api/.../business/entrega/service/PainelEntregasService.java`) para incluir `marcoMaisRecente`, resolvido a partir do `CheckpointGps` de tipo `a_caminho`/`chegada` mais recente do trajeto de cada entrega (FR-006; dependência cruzada com HU19, ver `../HU19-visualizar-painel-entregas-dia/tasks.md` T014) — depende de T004 — resolução em si vive em `ViagemService.marcoMaisRecente(entregaId)` (mesmo domínio do `CheckpointGps`), consumida por `PainelEntregasService`/`PainelEntregasMapper` via injeção de `ViagemService`, nunca acessando `CheckpointGpsRepository` diretamente (CONVENTIONS.md 2.1)

**Checkpoint**: A User Story 1 está funcional e testável de forma independente, exceto a notificação em si (depende de HU18)

---

## Phase Final: Polish & Cross-Cutting Concerns

- [x] T009 [P] Adicionar logging estruturado de cada marco registrado (incluindo quando a notificação foi um no-op por falta de contato ou por HU18 ainda não implementada) em `ViagemService.java` — `registrarCheckpoint` já logava cada checkpoint; `NoOpMensagemService` loga em `debug` cada chamada não efetivada por falta de implementação de HU18
- [ ] T010 Executar a validação de `quickstart.md` desta HU (`mile_bag_documentacao/specs/HU20-registrar-marcos-progresso-entrega/quickstart.md`) — **parcial**: os cenários foram exercitados por testes unitários (Mockito) em `ViagemServiceTest`/`PainelEntregasServiceTest` (88/88 testes verdes); a validação HTTP ponta a ponta ainda não foi executada — **validado contra a API e o PostgreSQL reais em 2026-09-24** para o que a HU cobre no fluxo do motorista (ver `sessao/2026-09-24.md`, incluindo o que NÃO foi provado: Valhalla real, SMTP/IMAP/Telegram, OCR)
- [ ] T011 Quando HU18 for implementada: substituir `NoOpMensagemService` (T003) pela implementação real de `MensagemService`, sem exigir nenhuma mudança em `ViagemService` (T004) — é exatamente o propósito de T002/T003 ter definido a interface antecipadamente — **pendente**, aguardando implementação de HU18

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: sem dependências — pode começar imediatamente
- **Foundational (Phase 2)**: depende da conclusão do Setup — bloqueia a User Story 1
- **User Story 1 (Phase 3)**: depende da conclusão da Phase 2 e de HU04 já implementada
- **Polish (Final Phase)**: depende da conclusão da User Story 1; T011 depende de HU18 estar implementada

### Within User Story 1

- Hook de notificação no back-end (T004, T005) antes da integração completa do front-end poder ser validada de ponta a ponta
- Componente de UI (T006) pode ser feito em paralelo ao back-end, mas a integração (T007) depende do endpoint já existente de HU04
- T008 (integração com HU19) pode ser feita a qualquer momento depois de T004, em paralelo às demais

### Parallel Opportunities

- T002 e T003 (Foundational) podem ser feitas em sequência rápida (T003 depende de T002 existir)
- T006 pode ser desenvolvido em paralelo às tarefas de back-end (T002–T005)

---

## Parallel Example: User Story 1

```bash
# Back-end (hook de notificação) e front-end (botões) em paralelo:
Task: "Alterar ViagemService.registrarCheckpoint em mile_bag_api/.../business/viagem/service/ViagemService.java"
Task: "Implementar MarcosProgresso.tsx em mile_bag_app/.../rota/components/"
```

---

## Implementation Strategy

### MVP (única User Story desta HU)

1. Completar Phase 1: Setup
2. Completar Phase 2: Foundational (define a interface de notificação, sem esperar HU18)
3. Completar Phase 3: User Story 1
4. **Parar e validar**: rodar `quickstart.md` desta HU de forma isolada (requer HU04 já validada); a notificação em si só é testável depois de HU18
5. Entregar/demonstrar — o registro dos marcos e sua visibilidade no painel (HU19) já entregam valor de campo antes mesmo de HU18 existir

### Observação

Esta HU é desenhada para não bloquear em HU18: a interface `MensagemService` (T002) e sua implementação no-op (T003) permitem que todo o resto da HU (registro dos marcos, painel) seja implementado e validado independentemente. Quando HU18 existir, só T011 precisa ser feita.

---

## Notes

- `[P]` = arquivos diferentes, sem dependências entre si
- `[US1]` mapeia a tarefa à única história desta HU, para rastreabilidade
- Sem tarefas de teste (não solicitadas no spec desta HU)
- Fazer commit após cada tarefa ou grupo lógico de tarefas
- Parar no checkpoint da Phase 3 para validar a história isoladamente antes de seguir para HU21
