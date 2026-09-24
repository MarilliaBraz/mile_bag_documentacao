---

description: "Task list for HU17 — Conferir e corrigir meu relatório quinzenal"
---

# Tasks: HU17 — Conferir e corrigir meu relatório quinzenal

**Input**: Design documents from `mile_bag_documentacao/specs/HU17-conferir-corrigir-relatorio-quinzenal/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [data-model.md](./data-model.md), [contracts/relatorio-motorista-api.md](./contracts/relatorio-motorista-api.md), [quickstart.md](./quickstart.md)

**Tests**: Não solicitados no spec — omitidos.

**Organization**: HU17 tem uma única User Story (P1). Todas as tarefas de implementação carregam `[US1]`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Pode rodar em paralelo (arquivos diferentes, sem dependência entre si)
- **[US1]**: Tarefa pertence à User Story 1 desta HU
- Caminhos de arquivo exatos, conforme `plan.md` → Project Structure

---

## Phase 1: Setup

**Purpose**: Preparar a feature de relatório do motorista no front-end.

- [x] T001 Criar a feature `mile_bag_app/src/features/motorista/relatorio-quinzenal/` (se ainda não existir) — feature criada

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Persistência de `AjusteViagem` — pré-requisito bloqueante de toda a User Story, e também da tarefa de HU12 que passa a consumi-la (T013).

**⚠️ CRITICAL**: Nenhuma tarefa da Phase 3 pode começar antes desta fase.

- [x] T002 Criar migração Flyway para a tabela `ajuste_viagem` (`id`, `viagem_id` referência, `campo` enum `KM_IDA|KM_VOLTA|TARIFA_APLICADA|VALOR_PEDAGIO`, `valor_anterior` texto, `valor_novo` texto, `justificativa` texto NOT NULL, `motorista_id` referência, `criado_em`) em `mile_bag_api/src/main/resources/db/migration/V<próxima>__create_ajuste_viagem.sql` — tabela somente-inserção, sem coluna de atualização (RD13) — feita em `V25__criar_tabela_ajuste_viagem.sql`, com RLS por tenant (mesmo padrão de toda tabela de negócio) e `CHECK (btrim(justificativa) <> '')` reforçando FR-004 já no banco
- [x] T003 Criar entidade JPA `AjusteViagem` e o enum `CampoAjusteViagem` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/model/AjusteViagem.java` (depende de T002) — **desvio**: `CampoAjusteViagem` ficou em arquivo próprio (`CampoAjusteViagem.java`), não dentro de `AjusteViagem.java`, seguindo a convenção já usada em todo o projeto (um top-level type por arquivo)
- [x] T004 [P] Criar `AjusteViagemRepository` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/repository/AjusteViagemRepository.java`, com consulta do ajuste mais recente por `(viagemId, campo)` e do histórico completo por `viagemId` ordenado por `criadoEm` decrescente (depende de T003)

**Checkpoint**: `AjusteViagem` persistível e consultável — a User Story 1 pode começar. Isso também desbloqueia T013 (HU12 passa a resolver o valor vigente considerando ajustes).

---

## Phase 3: User Story 1 - Conferir e corrigir meu relatório quinzenal antes do fechamento (Priority: P1) 🎯 MVP

**Goal**: O motorista visualiza e imprime seu relatório do período em andamento e pode corrigir, com justificativa obrigatória, os valores calculados (quilometragem, tarifa aplicada, pedágio) de suas próprias entregas, sem que isso apague o valor finalmente consolidado do trajeto.

**Independent Test**: Com uma entrega já com trajeto consolidado (HU04), acessar o relatório, tentar salvar uma correção sem justificativa (deve ser recusado), salvar uma correção com justificativa (deve ser aceito e refletido no relatório), e confirmar que o valor original continua visível no histórico.

### Implementation for User Story 1

- [x] T005 [P] [US1] Implementar `RelatorioMotoristaService.consultarRelatorio(motoristaId, periodoInicio, periodoFim)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/RelatorioMotoristaService.java`, retornando as entregas do motorista com trajeto consolidado no período, com os valores vigentes (depende de T004; FR-001) — base de entregas "elegíveis" reaproveitada de `FechamentoService` (comprovante dentro do período), restrita ao motorista autenticado; `tarifaAplicada`/`valorPedagio` vêm `null` (nunca um zero inventado) quando `AjusteViagemService` não consegue resolver um valor original (ver T006)
- [x] T006 [US1] Implementar `AjusteViagemService.resolverValorVigente(trajetoId, campo)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/AjusteViagemService.java` — retorna o `valorNovo` do ajuste mais recente daquele campo, ou o valor final consolidado do `Trajeto` se não houver ajuste; usado por T005 e por HU12 (T013) (depende de T004) — **desvio relevante**: retorna `Optional<BigDecimal>`, não `BigDecimal` — para `TARIFA_APLICADA`/`VALOR_PEDAGIO` sem ajuste, o valor original nem sempre é calculável (tarifa não configurada; pedágio sinalizado sem praça cadastrada vinculável, mesma limitação conhecida que já existia em `FechamentoService`), e cada consumidor decide o que fazer com a ausência (T013 marca PENDENTE; o relatório mostra `null`) em vez de um zero inventado; `KM_IDA`/`KM_VOLTA` nunca vêm vazios uma vez que o trajeto está consolidado
- [x] T007 [US1] Implementar `AjusteViagemService.registrarAjuste(trajetoId, motoristaId, campo, valorNovo, justificativa)`, validando que o trajeto pertence a uma entrega do `motoristaId` informado (FR-007), que o trajeto existe e está consolidado (FR-008), e que `justificativa` não é vazia (FR-004) — calcula `valorAnterior` chamando `resolverValorVigente` antes de persistir o novo registro (depende de T004, T006) — quando `resolverValorVigente` vem vazio (ver T006), a correção é recusada (400): não há valor calculado para corrigir
- [x] T008 [US1] Implementar `RelatorioMotoristaController` com `GET /api/v1/motorista/relatorio-quinzenal` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/controller/RelatorioMotoristaController.java`, resolvendo `motoristaId` a partir do claim do token — nunca de parâmetro do cliente (depende de T005)
- [x] T009 [US1] Implementar `AjusteViagemController` com `POST /api/v1/motorista/viagens/{viagemId}/ajustes` e `GET /api/v1/motorista/viagens/{viagemId}/ajustes` em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/controller/AjusteViagemController.java`, retornando 400/403/404 conforme `contracts/relatorio-motorista-api.md` (depende de T007)
- [x] T010 [US1] Criar tela de relatório em `mile_bag_app/src/features/motorista/relatorio-quinzenal/RelatorioQuinzenal.tsx`, consumindo `GET /api/v1/motorista/relatorio-quinzenal`, com folha de estilo `@media print` dedicada — sem navegação, layout pronto para impressão (depende de T008; FR-002, RI11) — **validado no navegador contra a API real (2026-09-24)**: tabela do período (quinzena corrente por padrão), botão Imprimir e classe `.nao-imprimir` em `@media print` (`index.css`); a impressão em si não foi exercitada
- [x] T011 [US1] Criar `AjusteForm.tsx` em `mile_bag_app/src/features/motorista/relatorio-quinzenal/`, com um campo de justificativa obrigatório que bloqueia o botão de salvar enquanto vazio, consumindo `POST /api/v1/motorista/viagens/{viagemId}/ajustes`, integrado a cada linha editável de `RelatorioQuinzenal.tsx` (depende de T009, T010; FR-003, FR-004, Acceptance Scenario 2) — `AjusteForm.tsx` com justificativa obrigatória (botão desabilitado sem justificativa/número válido); duas correções seguidas no mesmo campo validadas, valor original preservado. **desvio de contrato**: o item do relatório passou a devolver `viagemId` (necessário para `POST .../viagens/{viagemId}/ajustes`) — contrato de HU17 e `ItemRelatorioMotoristaResponse` atualizados
- [x] T012 [US1] Exibir, em `RelatorioQuinzenal.tsx`, o valor finalmente consolidado do trajeto ao lado do valor vigente quando `temAjuste = true`, com um link para o histórico completo de ajustes daquele trajeto (`GET .../ajustes`) (depende de T010; RI11, Acceptance Scenario 3 e 5) — `HistoricoAjustes.tsx` mostra o valor original (o `valorAnterior` do ajuste mais antigo do campo) e a lista de correções; a linha exibe "corrigido" quando `temAjuste`

**Checkpoint**: Relatório e registro de ajuste funcionais de ponta a ponta — testável de forma independente, desde que um Trajeto consolidado já exista (produzido por HU04).

---

## Final Phase: Polish & Cross-Cutting Concerns

- [x] T013 Ajustar `FechamentoService` (HU12, `mile_bag_api/.../business/fechamento/service/`) para chamar `AjusteViagemService.resolverValorVigente` ao montar cada `ItemFechamento`, em vez de usar diretamente os campos finais brutos de `Trajeto` (depende de T006; FR-006, dependência cruzada com HU12 — ver `research.md` item 4) — efeito colateral positivo: `FechamentoService` deixou de depender diretamente de `TabelaTarifaService`/`BagagemCaronaService`/`ObjectMapper` (toda a resolução de tarifa/pedágio migrou para `AjusteViagemService`), reduzindo o acoplamento do serviço de fechamento
- [x] T014 [P] Adicionar índice em `ajuste_viagem (viagem_id, campo, criado_em DESC)` para a consulta de "valor mais recente" não degradar conforme o histórico cresce
- [ ] T015 Executar a validação descrita em [quickstart.md](./quickstart.md) — **parcial**: os 8 passos foram exercitados por testes unitários (Mockito) equivalentes em `AjusteViagemServiceTest`/`RelatorioMotoristaServiceTest`/`FechamentoServiceTest` (83/83 testes verdes, incluindo `TenantIsolationTest`, que roda a migração `V25` contra PostgreSQL real via Testcontainers); a validação HTTP ponta a ponta descrita no quickstart (servidor rodando, chamadas reais, passo 7 com HU12) ainda não foi executada — **validado contra a API e o PostgreSQL reais em 2026-09-24** para o que a HU cobre no fluxo do motorista (ver `sessao/2026-09-24.md`, incluindo o que NÃO foi provado: Valhalla real, SMTP/IMAP/Telegram, OCR)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Sem dependências — pode começar imediatamente.
- **Foundational (Phase 2)**: Depende da Phase 1 — BLOQUEIA toda a Phase 3.
- **User Story 1 (Phase 3)**: Depende da Phase 2 completa.
- **Polish (Final Phase)**: Depende da Phase 3 completa (T013 depende especificamente de T006).

### Dependência entre features (fora desta HU)

- Esta HU **depende de** [HU04](../HU04-iniciar-viagem-rota-congelada/spec.md): não há o que ajustar antes de um `Trajeto` consolidado existir (FR-008).
- [HU12](../HU12-gerar-fechamento-quinzenal/spec.md) **depende desta HU** para refletir ajustes no pagamento: T013 é a integração — se HU12 já estiver implementada sem essa chamada, T013 é o ponto de reconciliação.
- [HU09](../HU09-configurar-tabelas-tarifa/spec.md) e [HU10](../HU10-cadastrar-pracas-pedagio/spec.md) não são pré-requisito direto desta HU (o motorista corrige o valor final aplicado, não reconfigura a tabela de tarifa ou o cadastro de pedágio).

### Parallel Opportunities

- T004 (Foundational) não tem par paralelo nesta HU (única tarefa da fase além das sequenciais T002/T003).
- T005 pode começar em paralelo com o início da Phase 1 (Setup), já que dependem só de T004, não de T001.
- T014 (Polish) pode rodar em paralelo com T015.

---

## Parallel Example: User Story 1

```bash
# Depois que T004 (repository) estiver pronto, o serviço de consulta e o de
# ajuste podem ser desenvolvidos em paralelo até T007 depender de T006:
Task: "Implementar RelatorioMotoristaService.consultarRelatorio em mile_bag_api/.../service/RelatorioMotoristaService.java"
Task: "Implementar AjusteViagemService.resolverValorVigente em mile_bag_api/.../service/AjusteViagemService.java"
```

---

## Implementation Strategy

### MVP First (User Story 1 única)

1. Completar Phase 1: Setup
2. Completar Phase 2: Foundational (CRITICAL — `AjusteViagem` é a base de tudo)
3. Completar Phase 3: User Story 1
4. **STOP and VALIDATE**: rodar [quickstart.md](./quickstart.md) e confirmar os 5 cenários de aceite do spec
5. Completar T013 (Polish) para o ajuste realmente afetar o fechamento — sem essa tarefa, a HU fica "visualmente completa" mas sem efeito no pagamento (FR-006)

### Incremental Delivery

Como esta HU tem uma única User Story, a entrega é binária (T001–T015 completas). T013 é a tarefa mais fácil de esquecer por viver formalmente em outra HU (HU12) — priorizar antes de considerar a feature pronta.

---

## Notes

- [P] = arquivos diferentes, sem dependência entre si.
- [US1] mapeia a tarefa à única User Story desta HU.
- Sem tarefas de teste automatizado — não solicitadas no spec.
- Fazer commit após cada tarefa ou grupo lógico coeso.
- Parar no checkpoint da Phase 3 para validar a história de forma independente antes de seguir para o Polish.
