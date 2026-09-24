---

description: "Task list for HU04 — Iniciar a viagem e registrar o trajeto real"
---

# Tasks: HU04 — Iniciar a viagem e registrar o trajeto real

**Input**: Design documents from `mile_bag_documentacao/specs/HU04-iniciar-viagem-rota-congelada/`

**Regenerated**: 2026-09-09 — substitui a lista de tarefas do modelo de snapshot único imutável pelo modelo de trajeto append-only (`Trajeto` + `CalculoRota` + `CheckpointGps`), com recálculo livre de rota e consolidação com divergência (RN14).

**Prerequisites**: plan.md, spec.md, data-model.md, contracts/viagem-api.md, research.md, quickstart.md. Depende de HU03 já implementada, com recálculo de rota liberado a qualquer momento da execução (não só antes de iniciar a viagem). Depende de HU11 para o limiar de divergência configurável por tenant (usa o padrão do sistema enquanto HU11 não estiver implementada).

**Status (2026-09-24)**: back-end concluído em sessões anteriores (as caixas de seleção só foram atualizadas agora, junto com o front-end) e coberto por `ViagemServiceTest`; front-end concluído em 2026-09-24. Resta apenas T026 (validação ponta a ponta contra o back-end real). O limiar de divergência de RN14 usa hoje o *fallback* (20% ou 3 km) — a configuração por tenant depende de HU11, ainda não implementada (ver comentário em `ViagemService`).

**Tests**: Não solicitados no spec desta HU — nenhuma tarefa de teste incluída (`ViagemServiceTest` foi adicionado mesmo assim, seguindo a prática estabelecida no projeto).

**Organization**: Esta HU tem uma única User Story (US1, P1) — todas as tarefas de implementação carregam o rótulo `[US1]`.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Pode rodar em paralelo (arquivos diferentes, sem dependência de tarefa incompleta)
- **[US1]**: Tarefa da User Story 1 (única história desta HU)
- Caminhos de arquivo exatos incluídos em cada descrição

---

## Phase 1: Setup

**Purpose**: Estrutura inicial de pacotes para esta HU

- [x] T001 Criar estrutura de pacotes `controller/`, `service/`, `repository/`, `model/` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Persistência append-only e isolamento multi-tenant que bloqueiam a implementação da história

**⚠️ CRITICAL**: Nenhuma tarefa da Phase 3 pode começar antes desta fase estar completa

- [x] T002 Criar migração Flyway para a tabela `trajeto` (`id`, `entrega_id` — FK única, `status`, `data_inicio`, `km_ida_final`, `km_volta_final`, `pracas_pedagio_final` — JSON, `tempo_final`, `justificativa_divergencia` — nullable até o encerramento) em `mile_bag_api/src/main/resources/db/migration/`
- [x] T003 [P] Criar migração Flyway para a tabela `calculo_rota` (`id`, `trajeto_id` — FK, `km_ida`, `km_volta`, `pracas_pedagio` — JSON, `tempo_estimado`, `origem_selecao`, `data_hora`, `eh_rota_inicial`) na mesma migração ou seguinte de T002
- [x] T004 [P] Criar migração Flyway para a tabela `checkpoint_gps` (`id`, `trajeto_id` — FK, `tipo`, `lat`, `lng`, `data_hora`, `ausente`) na mesma migração ou seguinte de T002
- [x] T005 [P] Criar entidades `Trajeto`, `CalculoRota` e `CheckpointGps` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/model/`, com `CalculoRota` e `CheckpointGps` sem setters após a criação (imutabilidade por registro, conforme `data-model.md`); `Trajeto` expõe apenas os campos finais como preenchíveis uma única vez, na consolidação
- [x] T006 Adicionar política de Row Level Security para isolamento por tenant nas três tabelas, na mesma migração de T002
- [x] T007 Adicionar constraint de unicidade em `trajeto.entrega_id` (FR-005, um trajeto por entrega) e garantir, via constraint ou trigger, no máximo um `calculo_rota.eh_rota_inicial = true` por `trajeto_id`

**Checkpoint**: Fundação pronta — a User Story 1 pode ser implementada

---

## Phase 3: User Story 1 - Iniciar a viagem e recalcular a rota livremente (Priority: P1) 🎯 MVP

**Goal**: Ao iniciar a viagem, o sistema registra o ponto de partida e o cálculo de rota inicial; durante a execução, o motorista pode recalcular a rota livremente (cada cálculo preservado no histórico); ao encerrar, o sistema consolida o trajeto e — se a divergência atingir o limiar de RN14 — exige justificativa, sem bloquear a conclusão.

**Independent Test**: Com uma rota já selecionada (HU03), iniciar a viagem, recalcular a rota ao menos uma vez, e verificar que o trajeto final reflete a sequência completa de cálculos e checkpoints, sem que nenhum registro anterior tenha sido apagado.

### Implementation for User Story 1

- [x] T008 [P] [US1] Implementar `TrajetoRepository`, `CalculoRotaRepository` e `CheckpointGpsRepository`, sem métodos de atualização expostos para registros já criados (a ausência do `UPDATE` é o mecanismo de imutabilidade por registro — ver `contracts/viagem-api.md`), em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/repository/`
- [x] T009 [US1] Implementar `ViagemService.iniciarViagem`, lendo a última seleção de rota registrada pela entrega (`PropostaRota` de HU03), criando o `Trajeto` (`status = em_execucao`), o `CalculoRota` inicial (`eh_rota_inicial = true`) e o `CheckpointGps` de partida e, na mesma transação, atualizando `Entrega.status` para `EntregaStatus.EM_ANDAMENTO` (enum canônico de `../HU02-autoatribuir-entrega/data-model.md`), em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/ViagemService.java` (depende de T008)
- [x] T010 [US1] Adicionar validação: entrega sem rota selecionada retorna `422` (FR-001), em `ViagemService.java`
- [x] T011 [US1] Adicionar validação: entrega que já possui trajeto iniciado retorna `409` (FR-005), em `ViagemService.java`
- [x] T012 [US1] Implementar sinalização, no `CalculoRota`, de trechos de pedágio identificados sem valor cadastrado, sem bloquear a criação (FR-010, Edge Case), em `ViagemService.java`
- [x] T013 [US1] Implementar `ViagemService.registrarCalculoRota`, criando um novo `CalculoRota` a cada recálculo de HU03 durante a execução (`eh_rota_inicial = false`), sem alterar ou remover cálculos anteriores (FR-003, FR-004), em `ViagemService.java` (depende de T009) — acionado pelo endpoint de seleção de rota de HU03, não por um endpoint próprio desta HU
- [x] T014 [US1] Implementar `ViagemService.registrarCheckpoint`, criando um `CheckpointGps` do tipo informado (`a_caminho`, `chegada`, `comprovante`, `ocorrencia`), aceitando `lat`/`lng` ausentes (`ausente = true`) sem bloquear (FR-006, Edge Case), em `ViagemService.java` (depende de T009)
- [x] T015 [US1] Implementar `ViagemService.encerrarTrajeto`: consolida `km_ida_final`, `km_volta_final`, `pracas_pedagio_final` e `tempo_final` a partir do histórico de `CalculoRota`/`CheckpointGps` (FR-007); compara o total ida+volta com o `CalculoRota` de `eh_rota_inicial = true` usando o limiar de RN14 (lido da configuração do tenant, HU11, com *fallback* para 20% ou 3 km — o que for maior); se a divergência atingir o limiar e `justificativaDivergencia` não vier preenchida, retorna `422` sem alterar o estado (FR-008); operação idempotente — reenviar após `status = encerrado` retorna o resultado já consolidado (ver `research.md`), em `ViagemService.java` (depende de T009, T013, T014)
- [x] T016 [US1] Implementar endpoint `POST /api/v1/entregas/{entregaId}/viagem/iniciar` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/controller/ViagemController.java` (depende de T009–T012)
- [x] T017 [US1] Implementar endpoint `GET /api/v1/entregas/{entregaId}/viagem` (consulta do trajeto, com histórico completo) em `ViagemController.java` (depende de T008)
- [x] T018 [US1] Implementar endpoint `POST /api/v1/entregas/{entregaId}/viagem/checkpoints` em `ViagemController.java` (depende de T014)
- [x] T019 [US1] Implementar endpoint `POST /api/v1/entregas/{entregaId}/viagem/encerrar` em `ViagemController.java` (depende de T015)
- [x] T020 [P] [US1] Implementar ação "iniciar viagem", encadeada à seleção de rota de HU03, em `mile_bag_app/src/features/motorista/rota/components/IniciarViagem.tsx`
- [x] T021 [US1] Implementar chamada de API (iniciar viagem, recalcular rota, consultar trajeto, registrar checkpoint, encerrar) em `mile_bag_app/src/features/motorista/rota/services/viagemService.ts` (depende de T016–T019 — contratos de API)
- [x] T022 [US1] Manter a tela de rota (HU03) acessível durante toda a execução da viagem, permitindo recálculo a qualquer momento, não só antes de iniciar (RI03), em `mile_bag_app/src/features/motorista/rota/components/TelaRota.tsx` (depende de T021)
- [x] T023 [US1] Implementar exibição do histórico de cálculos de rota e do estado atual do trajeto (sem os valores finais, que só existem após o encerramento) em `mile_bag_app/src/features/motorista/rota/components/ResumoViagem.tsx` (depende de T021)
- [x] T024 [US1] Implementar campo de justificativa de divergência, exibido apenas quando o encerramento retornar `422` (FR-008), sem impedir o motorista de tentar novamente após preenchê-lo, em `mile_bag_app/src/features/motorista/rota/components/JustificativaDivergencia.tsx` (depende de T021)

**Checkpoint**: A User Story 1 está funcional e testável de forma independente

---

## Phase Final: Polish & Cross-Cutting Concerns

- [x] T025 [P] Adicionar logging estruturado do início de viagem, de cada recálculo de rota, de cada checkpoint e da consolidação (incluindo quando a divergência de RN14 é atingida) em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/ViagemService.java`
- [ ] T026 Executar a validação de `quickstart.md` desta HU (`mile_bag_documentacao/specs/HU04-iniciar-viagem-rota-congelada/quickstart.md`), incluindo o teste de recálculo livre, o teste de divergência com e sem justificativa, e o teste de idempotência da consolidação — **parcial**: o fluxo do front-end (iniciar viagem → resumo do trajeto → encerrar → recusa por divergência com 422 → reenvio com justificativa → trajeto consolidado) foi verificado no navegador com a API simulada, sem erros no console; falta a validação ponta a ponta contra o back-end real, incluindo o teste de idempotência — **validado contra a API e o PostgreSQL reais em 2026-09-24** para o que a HU cobre no fluxo do motorista (ver `sessao/2026-09-24.md`, incluindo o que NÃO foi provado: Valhalla real, SMTP/IMAP/Telegram, OCR)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: sem dependências — pode começar imediatamente
- **Foundational (Phase 2)**: depende da conclusão do Setup — bloqueia a User Story 1
- **User Story 1 (Phase 3)**: depende da conclusão da Phase 2 e da HU03 já implementada com recálculo liberado
- **Polish (Final Phase)**: depende da conclusão da User Story 1

### Within User Story 1

- Repositórios (T008) antes do serviço (T009–T015)
- `iniciarViagem` (T009) antes de `registrarCalculoRota`/`registrarCheckpoint`/`encerrarTrajeto` (T013–T015), que dependem de um trajeto já existente
- Serviço (T009–T015) antes dos endpoints (T016–T019)
- Componente de UI de início (T020) pode ser feito em paralelo aos endpoints de back-end, mas a integração (T021–T024) depende dos contratos de API já implementados

### Parallel Opportunities

- T003, T004, T005 (Foundational) podem ser feitas em paralelo entre si
- T020 pode ser desenvolvido em paralelo às tarefas de back-end (T008–T019)

---

## Parallel Example: User Story 1

```bash
# Repositórios (sem update) e componente de UI podem avançar em paralelo:
Task: "Implementar TrajetoRepository/CalculoRotaRepository/CheckpointGpsRepository em mile_bag_api/.../business/viagem/repository/"
Task: "Implementar IniciarViagem.tsx em mile_bag_app/.../rota/components/"
```

---

## Implementation Strategy

### MVP (única User Story desta HU)

1. Completar Phase 1: Setup
2. Completar Phase 2: Foundational (bloqueia a história)
3. Completar Phase 3: User Story 1
4. **Parar e validar**: rodar `quickstart.md` desta HU de forma isolada (requer HU03 já validada, com recálculo liberado), com atenção especial ao teste de divergência e ao teste de idempotência da consolidação
5. Entregar/demonstrar — com esta HU concluída, o núcleo do problema central do projeto (rastreabilidade do cálculo de pagamento) está resolvido, sem travar a rota do motorista

### Observação

Esta HU fecha o núcleo de execução da entrega antes do comprovante (HU06) — na verdade, o encerramento do trajeto (T015/T019) é acionado pelo próprio fluxo de HU06/HU07 no momento em que a entrega é concluída, não por uma ação isolada do motorista. O trajeto consolidado aqui é consumido, sem recálculo, pelo fechamento financeiro (User Story 2 do spec guarda-chuva, fora do escopo desta HU).

---

## Notes

- `[P]` = arquivos diferentes, sem dependências entre si
- `[US1]` mapeia a tarefa à única história desta HU, para rastreabilidade
- Sem tarefas de teste (não solicitadas no spec desta HU)
- Fazer commit após cada tarefa ou grupo lógico de tarefas
- Parar no checkpoint da Phase 3 para validar a história isoladamente, com foco no recálculo livre e na consolidação com divergência, antes de seguir para HU05/HU06
