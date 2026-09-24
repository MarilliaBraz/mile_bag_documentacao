---

description: "Task list for HU16 — Gerenciar planos de assinatura"
---

# Tasks: HU16 — Gerenciar planos de assinatura

**Input**: Design documents from `mile_bag_documentacao/specs/HU16-gerenciar-planos-assinatura/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [data-model.md](./data-model.md), [contracts/planos-api.md](./contracts/planos-api.md), [quickstart.md](./quickstart.md)

**Tests**: Não solicitados no spec — omitidos.

**Organization**: HU16 tem uma única User Story (P1). Todas as tarefas de implementação carregam `[US1]`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Pode rodar em paralelo (arquivos diferentes, sem dependência entre si)
- **[US1]**: Tarefa pertence à User Story 1 desta HU
- Caminhos de arquivo exatos, conforme `plan.md` → Project Structure

---

## Phase 1: Setup

**Purpose**: Preparar a feature de administração de planos no front-end (o back-end reaproveita `business/tenant`, já existente por causa de HU14/HU15).

- [x] T001 Criar a feature `mile_bag_app/src/features/back-office/planos/` (se ainda não existir) — feature criada

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Persistência de `PlanoAssinatura` e do histórico de plano por tenant — pré-requisito bloqueante de toda a User Story, e também da tarefa T009 de HU14 (associação de tenant a plano).

**⚠️ CRITICAL**: Nenhuma tarefa da Phase 3 pode começar antes desta fase.

- [x] T002 Criar migração Flyway para a tabela `plano_assinatura` (`id`, `nome`, `limite_motoristas_ativos` > 0, `limite_volume_mensal_bdos` > 0, `criado_em`) em `mile_bag_api/src/main/resources/db/migration/V<próxima>__create_plano_assinatura.sql` — tabela global da plataforma, sem coluna discriminadora de tenant e sem política de Row Level Security por tenant — **desvio**: a tabela já existia (versão mínima de HU14, só `id`/`nome`/`ativo`); feita como `ALTER TABLE` em `V24__implementa_hu16_planos_assinatura.sql` (remove `ativo`, nunca usado; adiciona os dois limites e `criado_em`; `CHECK` > 0 em ambos os limites), não uma criação do zero
- [x] T003 Criar migração Flyway para a tabela `historico_plano_tenant` (`tenant_id` referência, `plano_id` referência, `vigente_desde`, `vigente_ate` nullable, `uso_excedeu_limite_na_troca` booleano) em `mile_bag_api/src/main/resources/db/migration/V<próxima>__create_historico_plano_tenant.sql`, com índice garantindo no máximo um registro com `vigente_ate = null` por `tenant_id` (depende de T002; pode ser a mesma migração ou a seguinte) — feita na mesma `V24`, incluindo backfill do histórico a partir do antigo `tenant.plano_id` antes de remover essa coluna
- [x] T004 Criar entidade JPA `PlanoAssinatura` em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/model/PlanoAssinatura.java` (depende de T002)
- [x] T005 Criar entidade JPA `HistoricoPlanoTenant` em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/model/HistoricoPlanoTenant.java` (depende de T003)
- [x] T006 [P] Criar `PlanoAssinaturaRepository` em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/repository/PlanoAssinaturaRepository.java`, com consulta de contagem de tenants associados a um plano (depende de T004) — **desvio**: a contagem de tenants associados (`countByPlanoIdAndVigenteAteIsNull`) vive em `HistoricoPlanoTenantRepository` (T007), não aqui, já que é uma consulta sobre `historico_plano_tenant`, não sobre `plano_assinatura`; este repositório permanece um `JpaRepository` simples (já existia desde HU14)
- [x] T007 [P] Criar `HistoricoPlanoTenantRepository` em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/repository/HistoricoPlanoTenantRepository.java`, com consulta do registro vigente (`vigenteAte = null`) por `tenantId` (depende de T005) — inclui também `countByPlanoIdAndVigenteAteIsNull` (ver desvio de T006)

**Checkpoint**: `PlanoAssinatura` e `HistoricoPlanoTenant` persistíveis e consultáveis — a User Story 1 pode começar. Isso também desbloqueia T009 de HU14 (associação de tenant a plano existente), caso ainda não tenha sido implementada com uma entidade mínima provisória.

---

## Phase 3: User Story 1 - Cadastrar, associar e alterar planos de assinatura (Priority: P1) 🎯 MVP

**Goal**: O administrador da plataforma cadastra planos com limites de motoristas ativos e volume mensal de BDOs, associa tenants a eles e pode trocar o plano de um tenant a qualquer momento, sem reimplantação.

**Independent Test**: Cadastrar um plano com limites definidos, associá-lo a um tenant existente, e depois trocar esse tenant para um segundo plano com limites diferentes — sem qualquer etapa de reimplantação.

### Implementation for User Story 1

- [x] T008 [P] [US1] Criar `PlanoAssinaturaRequestDTO` (`nome`, `limiteMotoristasAtivos`, `limiteVolumeMensalBdos`) e `PlanoAssinaturaResponseDTO` (inclui contagem de tenants associados) em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/dto/` — **desvio**: seguindo a convenção já usada nas demais HUs deste repositório (HU14/HU15/HU19), os DTOs são `record`s em `business/tenant/model/` (não em um pacote `dto/` separado, que não existe em nenhuma outra HU): `CriarPlanoRequest` (request) e `PlanoAssinaturaResponse`/`PlanoAssinaturaListItemResponse` (o segundo já inclui `tenantsAssociados`, cobrindo o "inclui contagem" do DTO de resposta)
- [x] T009 [US1] Implementar `PlanoAssinaturaService.criar(PlanoAssinaturaRequestDTO)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/service/PlanoAssinaturaService.java`, validando que ambos os limites são > 0 (depende de T006, T008; FR-001, Edge Case 3) — assinatura final `criar(String nome, int limiteMotoristasAtivos, int limiteVolumeMensalBdos)`, recebendo os campos já desestruturados do request record pelo controller
- [x] T010 [US1] Implementar `PlanoAssinaturaService.listar()` retornando cada plano com a contagem de tenants associados (via `HistoricoPlanoTenantRepository`, registros com `vigenteAte = null`) (depende de T006, T007)
- [x] T011 [US1] Implementar `PlanoAssinaturaService.remover(planoId)`, recusando a operação (exceção tratada como HTTP 409) quando houver ao menos um tenant associado (depende de T007; FR-005, Acceptance Scenario 3)
- [x] T012 [US1] Implementar `PlanoAssinaturaController` em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/controller/PlanoAssinaturaController.java` com `POST /api/v1/plataforma/planos`, `GET /api/v1/plataforma/planos` e `DELETE /api/v1/plataforma/planos/{id}`, restritos ao administrador da plataforma (depende de T008, T009, T010, T011)
- [x] T013 [US1] Implementar `TenantPlanoService.trocarPlano(tenantId, planoId)` em `mile_bag_api/src/main/java/com/marillia/milebag/business/tenant/service/TenantPlanoService.java`: em uma transação, fecha o registro `HistoricoPlanoTenant` vigente (`vigenteAte = agora`) e cria um novo (`vigenteDesde = agora`), consultando o uso atual do tenant (motoristas ativos, BDOs do mês) para preencher `usoExcedeuLimiteNaTroca` (depende de T005, T007; FR-002, FR-003, FR-004) — o "uso atual" é calculado com bridging manual de `TenantContext` (mesmo padrão de `ConviteAdministradorService.possuiAdministradorAtivo`), já que este service roda no contexto do administrador da plataforma, sem claim de tenant no JWT; "motoristas ativos" = motoristas distintos com entrega em aberto (`EntregaService.contarMotoristasAtivos`), já que a base ainda não tem cadastro de conta de motorista
- [x] T014 [US1] Implementar `PlanoAssinaturaController.trocarPlano(tenantId, planoId)` com `PUT /api/v1/plataforma/tenants/{tenantId}/plano`, retornando `{ planoVigente, usoExcedeuLimiteNaTroca }` e 404 quando `planoId` não existir (depende de T012, T013) — **desvio**: implementado em `TenantController` (não em `PlanoAssinaturaController`), por já compartilhar o path base `/plataforma/tenants/{id}/...` com `reenviarConvite` (HU15); ver nota em T012 do arquivo de tarefas de HU15 se existir referência cruzada
- [x] T015 [US1] Implementar `PlanoAssinaturaController.consultarPlanoDoTenant()` com `GET /api/v1/plano`, resolvendo `tenantId` a partir do claim do token, retornando `{ planoVigente, usoAtual, dentroDoLimite }` (depende de T007, T012; consumido também por FR-017 do spec-mãe)
- [x] T016 [US1] Garantir, em `TenantPlanoService.trocarPlano(...)` e na criação inicial via `TenantService.cadastrar(...)` (HU14), que a associação de um tenant a um plano usa exclusivamente `HistoricoPlanoTenant` como fonte de verdade do plano vigente — nenhuma outra tabela deve guardar `planoId` de forma redundante (depende de T013; integra com T009 de HU14, que deve ser ajustada para criar o primeiro registro de `HistoricoPlanoTenant` em vez de um campo direto em `Tenant`, se ainda não estiver assim) — `Tenant.planoId` removido por completo (era `updatable=false`, nunca teria refletido uma troca); `V24` faz o backfill de `historico_plano_tenant` a partir dele antes de descartar a coluna; `TenantService.cadastrar` agora chama `TenantPlanoService.associarInicial`
- [x] T017 [P] [US1] Criar tela de listagem e cadastro de planos em `mile_bag_app/src/features/back-office/planos/PlanosLista.tsx` e `PlanoForm.tsx`, consumindo `GET/POST /api/v1/plataforma/planos` — **validado no navegador contra a API e o PostgreSQL reais (2026-09-24)**: listagem com contagem de empresas por plano e cadastro (botão desabilitado com limites inválidos)
- [x] T018 [US1] Adicionar ação de remoção de plano na listagem, com tratamento de erro 409 (orientando a migrar tenants primeiro) em `PlanosLista.tsx` (depende de T017, T011) — remoção com confirmação inline; o botão só aparece quando `tenantsAssociados = 0` (a API ainda responde 409 se a condição mudar entre a listagem e o clique, e a mensagem aparece)
- [x] T019 [US1] Criar tela de troca de plano de um tenant em `mile_bag_app/src/features/back-office/planos/TrocarPlanoTenant.tsx`, consumindo `PUT /api/v1/plataforma/tenants/{tenantId}/plano` e exibindo alerta quando `usoExcedeuLimiteNaTroca = true` (depende de T014; FR-006) — **validado no navegador contra a API e o PostgreSQL reais (2026-09-24)**: troca de plano com atualização do plano vigente; o alerta de `usoExcedeuLimiteNaTroca` foi **provocado e visto na tela** em 2026-09-24 (plano com limite de 1 motorista e a empresa com 3 contas ativas: "Plano alterado para Minimo. Atenção: o uso atual da empresa já ultrapassa os limites do novo plano.", em cor de aviso). O uso de motoristas passou a contar as contas ativas (HU23)

**Checkpoint**: CRUD de planos, associação e troca de plano funcionais de ponta a ponta — testável de forma independente. HU14 depende desta HU para o campo `planoId` do cadastro de tenant.

---

## Final Phase: Polish & Cross-Cutting Concerns

- [x] T020 [P] Adicionar restrição de acesso: `GET /api/v1/plano` acessível ao administrador do próprio tenant; demais endpoints de `/api/v1/plataforma/planos` restritos ao administrador da plataforma — revisar `PlanoAssinaturaController` para os dois níveis de perfil — feito em `SecurityConfig` (`/api/v1/plano` com `hasRole(ADMINISTRADOR_TENANT)` antes do matcher geral de `/api/v1/plataforma/**`, que cobre os demais endpoints desta HU)
- [x] T021 Revisar consistência de nomenclatura de `PlanoAssinatura`/`HistoricoPlanoTenant` com o uso feito em `TenantService` (HU14) e em qualquer verificação de limite (FR-017 do spec-mãe), já que essas integrações foram desenhadas por HUs diferentes — `TenantService.cadastrar` valida `planoId` via `PlanoAssinaturaRepository.existsById` (400, não 404) para preservar o contrato de HU14 (`contracts/tenants-api.md`); `TenantResponse.de` passou a receber o `planoId` vigente explicitamente, resolvido por `TenantPlanoService.planoIdVigente`
- [ ] T022 Executar a validação descrita em [quickstart.md](./quickstart.md) — **parcial**: os 6 passos foram exercitados por testes unitários (Mockito) equivalentes em `PlanoAssinaturaServiceTest`/`TenantPlanoServiceTest` (63/63 testes verdes, incluindo `TenantIsolationTest`, que roda a migração `V24` contra PostgreSQL real via Testcontainers); a validação HTTP ponta a ponta descrita no quickstart (servidor rodando, chamadas reais) ainda não foi executada — **validado contra a API e o PostgreSQL reais em 2026-09-24** para o que a HU cobre no fluxo do motorista (ver `sessao/2026-09-24.md`, incluindo o que NÃO foi provado: Valhalla real, SMTP/IMAP/Telegram, OCR)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Sem dependências — pode começar imediatamente.
- **Foundational (Phase 2)**: Depende da Phase 1 — BLOQUEIA toda a Phase 3.
- **User Story 1 (Phase 3)**: Depende da Phase 2 completa.
- **Polish (Final Phase)**: Depende da Phase 3 completa.

### Dependência entre features (fora desta HU)

- [HU14](../HU14-cadastrar-empresa-assinante/spec.md) **depende desta HU**: o cadastro de tenant exige um `planoId` válido (FR-002 de HU14). Se HU14 foi implementada antes desta com uma entidade `PlanoAssinatura` mínima provisória, T016 acima cobre a reconciliação — substituir a entidade provisória pela definitiva desta HU.
- [HU15](../HU15-convidar-primeiro-administrador-tenant/spec.md) não depende diretamente desta HU.
- A verificação de limite de plano em tempo real (FR-017 do spec-mãe, ex.: bloquear novo motorista/BDO acima do limite) é responsabilidade das HUs que criam esses recursos, consumindo `GET /api/v1/plano` (T015) — não implementada aqui.

### Parallel Opportunities

- T006 e T007 (Foundational) podem rodar em paralelo.
- T008 e T017 podem rodar em paralelo, mas T017 só é útil de fato após T012 (endpoints) existir.
- T020 e T021 (Polish) podem rodar em paralelo.

---

## Parallel Example: User Story 1

```bash
# Repositórios de PlanoAssinatura e de HistoricoPlanoTenant são arquivos independentes:
Task: "Criar PlanoAssinaturaRepository em mile_bag_api/.../repository/PlanoAssinaturaRepository.java"
Task: "Criar HistoricoPlanoTenantRepository em mile_bag_api/.../repository/HistoricoPlanoTenantRepository.java"
```

---

## Implementation Strategy

### MVP First (User Story 1 única)

1. Completar Phase 1: Setup
2. Completar Phase 2: Foundational (CRITICAL — inclui a modelagem de histórico de plano)
3. Completar Phase 3: User Story 1
4. **STOP and VALIDATE**: rodar [quickstart.md](./quickstart.md) e confirmar os 4 cenários de aceite do spec
5. Entregar/demonstrar — desbloqueia o campo `planoId` de HU14

### Incremental Delivery

Como esta HU tem uma única User Story, a entrega é binária (T001–T022 completas). Por ser pré-requisito de dado de HU14, recomenda-se implementá-la antes ou em paralelo estreito com HU14, alinhando T016 entre as duas.

---

## Notes

- [P] = arquivos diferentes, sem dependência entre si.
- [US1] mapeia a tarefa à única User Story desta HU.
- Sem tarefas de teste automatizado — não solicitadas no spec.
- Fazer commit após cada tarefa ou grupo lógico coeso.
- Parar no checkpoint da Phase 3 para validar a história de forma independente antes de seguir para o Polish.
