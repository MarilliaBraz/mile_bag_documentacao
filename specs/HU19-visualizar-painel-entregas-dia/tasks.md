---

description: "Task list for HU19 — Visualizar o painel de entregas do dia"
---

# Tasks: HU19 — Visualizar o painel de entregas do dia

**Input**: Design documents from `mile_bag_documentacao/specs/HU19-visualizar-painel-entregas-dia/`

**Prerequisites**: plan.md, spec.md, data-model.md, contracts/painel-api.md, research.md, quickstart.md. Depende de HU02 (autoatribuição, incluindo o recebimento automático por e-mail de RF21), HU04, HU05, HU06 e HU07 já implementadas.

**Tests**: Não solicitados no spec desta HU — nenhuma tarefa de teste incluída. Adicionados de todo modo na implementação do back-end (`PainelEntregasServiceTest`, `BdosDisponiveisServiceTest`, unitários com Mockito), seguindo a prática já estabelecida no projeto após o gap de cobertura encontrado em RNF01.

**Organization**: Esta HU tem uma única User Story (US1, P1) — todas as tarefas de implementação carregam o rótulo `[US1]`.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Pode rodar em paralelo (arquivos diferentes, sem dependência de tarefa incompleta)
- **[US1]**: Tarefa da User Story 1 (única história desta HU)
- Caminhos de arquivo exatos incluídos em cada descrição

---

## Phase 1: Setup

**Purpose**: Estrutura inicial da feature de front-end (sem pacote novo no back-end — ver `plan.md`)

- [ ] T001 [P] Criar estrutura de pastas `components/`, `hooks/`, `services/`, `types/` em `mile_bag_app/src/features/motorista/painel-entregas/`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Consulta adicional ao repositório de `Entrega` que bloqueia a implementação da história

**⚠️ CRITICAL**: Nenhuma tarefa da Phase 3 pode começar antes desta fase estar completa

- [x] T002 Adicionar método `EntregaRepository.buscarPendentesPorMotorista(motoristaId)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/entrega/repository/EntregaRepository.java`, filtrando `status IN (ATRIBUIDA, EM_ANDAMENTO, REABERTA)` (FR-001) — implementado como `findByMotoristaResponsavelAndStatusInOrderByAtualizadoEmAsc(motoristaId, status)` (nomenclatura derivada do Spring Data, já usada no resto do repositório), ordenado por `atualizadoEm` (não `criadoEm` — ver comentário no código sobre reatribuição de entrega reaberta)
- [x] T002a [P] Adicionar método `BdoRepository.buscarDisponiveisPorTenant(tenantId)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/bdo/repository/BdoRepository.java`, filtrando `statusConferencia = confirmado` e sem `Entrega` associada, de qualquer `origem` (FR-007) — implementado como `findConfirmadosSemEntrega()`, sem parâmetro `tenantId`: o isolamento por tenant já é automático via RLS (mesma convenção do resto do repositório, ver comentário de classe)

**Checkpoint**: Fundação pronta — a User Story 1 pode ser implementada

---

## Phase 3: User Story 1 - Ver e navegar pelas entregas pendentes do dia (Priority: P1) 🎯 MVP

**Goal**: O motorista vê todas as entregas pendentes numa lista com contador, abre o detalhe de qualquer uma, e retorna automaticamente ao painel após encerrar uma entrega.

**Independent Test**: Autoatribuir duas ou mais entregas a um motorista, verificar o painel e o contador; encerrar uma e verificar que ela some da lista.

### Implementation for User Story 1

- [x] T003 [US1] Implementar `PainelEntregasService.consultarPainel(motoristaId)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/entrega/service/PainelEntregasService.java`, agregando `Entrega` (T002), `BDO` (campos resumidos), `BagagemCarona` (lista vinculada) e a existência de `Trajeto` (HU04) por entrega — depende de T002. `temTrajetoIniciado` derivado direto de `status == EM_ANDAMENTO` (data-model.md já define assim), sem consultar `ViagemService`. `marcoMaisRecente` sempre `null` por enquanto (ver T014)
- [x] T004 [US1] Implementar `PainelEntregasService.consultarDetalhe(entregaId, motoristaId)`, retornando o detalhe completo de uma entrega e validando que ela pertence ao motorista autenticado (`403` caso contrário) — depende de T002. Exceção nova `AcessoNegadoException` (`core/exception`), mapeada a 403 em `GlobalExceptionHandler`
- [x] T005 [US1] Implementar endpoint `GET /api/v1/motorista/painel-entregas` em `mile_bag_api/src/main/java/com/marillia/milebag/business/entrega/controller/PainelEntregasController.java`, resolvendo `motoristaId` a partir do claim do token (depende de T003)
- [x] T006 [US1] Implementar endpoint `GET /api/v1/entregas/{entregaId}/detalhe` em `PainelEntregasController.java` (depende de T004)
- [x] T006a [US1] Implementar `BdosDisponiveisService.consultarDisponiveis(tenantId)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/entrega/service/BdosDisponiveisService.java`, usando `BdoRepository.buscarDisponiveisPorTenant` (FR-007, depende de T002a) — sem parâmetro `tenantId` (RLS resolve, ver T002a)
- [x] T006b [US1] Implementar endpoint `GET /api/v1/motorista/bdos-disponiveis` em `PainelEntregasController.java`, resolvendo `tenantId` a partir do claim do token (depende de T006a) — endpoint não recebe nem repassa `tenantId` explicitamente (RLS)
- [x] T007 [P] [US1] Implementar `PainelEntregas.tsx` (as duas listas + contador) em `mile_bag_app/src/features/motorista/painel-entregas/components/PainelEntregas.tsx`, como tela inicial pós-login do app do motorista
- [x] T007a [P] [US1] Implementar `ListaBdosDisponiveis.tsx` em `mile_bag_app/src/features/motorista/painel-entregas/components/ListaBdosDisponiveis.tsx`, com a ação de autoatribuição de um toque por item (FR-008)
- [x] T008 [P] [US1] Implementar `DetalheEntrega.tsx` em `mile_bag_app/src/features/motorista/painel-entregas/components/DetalheEntrega.tsx`, exibindo passageiro, endereço, dados do BDO e bagagens carona vinculadas (FR-003) — **parcial**: mostra os dados da entrega, mas ainda não integra os fluxos por entrega de HU03/HU04/HU06/HU07/HU18/HU20/HU21 (nenhuma dessas telas existe neste front-end ainda)
- [x] T009 [US1] Implementar chamadas de API (painel, detalhe, BDOs disponíveis, autoatribuir — reaproveitando o contrato de HU02) em `mile_bag_app/src/features/motorista/painel-entregas/services/painelService.ts` (depende de T005, T006, T006b, e de `POST /api/v1/entregas/{bdoId}/autoatribuir` de HU02 — contratos de API)
- [x] T010 [US1] Conectar `PainelEntregas.tsx` a `DetalheEntrega.tsx` (navegação ao tocar num item da lista) e a cada fluxo de encerramento (HU06/HU07), retornando automaticamente ao painel com os dados atualizados ao concluir (FR-004, depende de T007–T009) — **parcial**: a navegação painel↔detalhe está feita; o retorno automático após HU06/HU07 não se aplica ainda (essas telas de encerramento não existem neste front-end)
- [x] T010a [US1] Conectar `ListaBdosDisponiveis.tsx`: ao autoatribuir um item, removê-lo dessa lista e atualizar a lista de entregas pendentes e o contador (FR-009, depende de T007a, T009)
- [ ] T011 [US1] Garantir que as duas listas funcionam a partir dos dados já sincronizados localmente (Dexie.js/IndexedDB, HU08) quando offline (FR-006), em `mile_bag_app/src/features/motorista/painel-entregas/hooks/usePainel.ts` (depende de T009) — **pendente**: a infraestrutura offline de HU08 ainda não foi iniciada neste front-end (só a dependência `dexie` está no `package.json`); hoje uma falha de rede só mostra a mensagem de erro, sem fallback local

**Checkpoint**: A User Story 1 está funcional e testável de forma independente

---

## Phase Final: Polish & Cross-Cutting Concerns

- [x] T012 [P] Adicionar logging estruturado da consulta ao painel (volume de itens retornados) em `mile_bag_api/src/main/java/com/marillia/milebag/business/entrega/service/PainelEntregasService.java`
- [ ] T013 Executar a validação de `quickstart.md` desta HU (`mile_bag_documentacao/specs/HU19-visualizar-painel-entregas-dia/quickstart.md`) — **parcial**: roteamento, redirecionamento pós-login e os estados de erro de cada tela verificados no navegador (servidor de desenvolvimento, sem back-end rodando) — sem exceções no console; o fluxo com dados reais contra a API ainda não foi validado ponta a ponta — **validado contra a API e o PostgreSQL reais em 2026-09-24** para o que a HU cobre no fluxo do motorista (ver `sessao/2026-09-24.md`, incluindo o que NÃO foi provado: Valhalla real, SMTP/IMAP/Telegram, OCR)
- [ ] T014 Dependência cruzada com HU20 (não bloqueante para T001–T013): quando HU20 for implementada, `PainelEntregasService.consultarPainel` (T003) MUST incluir o campo `marcoMaisRecente` na resposta, resolvido a partir do `CheckpointGps` de tipo `a_caminho`/`chegada` mais recente do trajeto de cada entrega — ver `../HU20-registrar-marcos-progresso-entrega/data-model.md` e `contracts/painel-api.md` (campo já documentado no contrato desta HU)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: sem dependências — pode começar imediatamente
- **Foundational (Phase 2)**: depende da conclusão do Setup — bloqueia a User Story 1
- **User Story 1 (Phase 3)**: depende da conclusão da Phase 2 e de HU02/HU04/HU05/HU06/HU07 já implementadas
- **Polish (Final Phase)**: depende da conclusão da User Story 1

### Within User Story 1

- Serviço (T003, T004) antes dos endpoints (T005, T006)
- Componentes de UI (T007, T008) podem ser feitos em paralelo aos endpoints de back-end, mas a integração (T009–T011) depende dos contratos de API já implementados

### Parallel Opportunities

- T007 e T008 podem ser desenvolvidos em paralelo entre si e em paralelo às tarefas de back-end (T002–T006)

---

## Parallel Example: User Story 1

```bash
# Componentes de front-end em paralelo:
Task: "Implementar PainelEntregas.tsx em mile_bag_app/.../painel-entregas/components/"
Task: "Implementar DetalheEntrega.tsx em mile_bag_app/.../painel-entregas/components/"
```

---

## Implementation Strategy

### MVP (única User Story desta HU)

1. Completar Phase 1: Setup
2. Completar Phase 2: Foundational (bloqueia a história)
3. Completar Phase 3: User Story 1
4. **Parar e validar**: rodar `quickstart.md` desta HU de forma isolada (requer HU02/HU04/HU05/HU06/HU07 já validadas)
5. Entregar/demonstrar — com esta HU concluída, o app do motorista passa a ter uma tela inicial de visão geral, em vez de depender de o motorista lembrar de cada entrega individualmente

### Observação

Esta HU se torna a tela inicial do app do motorista, precedendo a navegação para captura de BDO (HU01), rota/viagem (HU03/HU04), comprovante (HU06) e ocorrência (HU07). HU20 (marcos de progresso) exibirá seu marco mais recente dentro da lista de entregas pendentes, quando implementada. A lista de BDOs disponíveis (T002a, T006a, T006b, T007a, T010a) é a única forma de o motorista descobrir um BDO recebido automaticamente por e-mail (RF21, implementado em HU02) — sem ela, esse BDO fica sem via de descoberta na interface.

---

## Notes

- `[P]` = arquivos diferentes, sem dependências entre si
- `[US1]` mapeia a tarefa à única história desta HU, para rastreabilidade
- Sem tarefas de teste (não solicitadas no spec desta HU)
- Fazer commit após cada tarefa ou grupo lógico de tarefas
- Parar no checkpoint da Phase 3 para validar a história isoladamente antes de seguir para HU20/HU21
