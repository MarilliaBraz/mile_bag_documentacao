---

description: "Task list for HU18 — Trocar mensagens com o passageiro"
---

# Tasks: HU18 — Trocar mensagens com o passageiro

**Input**: Design documents from `mile_bag_documentacao/specs/HU18-trocar-mensagens-passageiro/`

**Prerequisites**: plan.md, spec.md, data-model.md, contracts/mensagens-api.md, research.md, quickstart.md. Depende de HU01 (e-mail do BDO) já implementada. Integra-se com HU04, HU06, HU07 e HU20 (chamadas de saída) — HU20 já define e usa a interface `MensagemService` com uma implementação no-op; esta HU a substitui pela implementação real.

**Tests**: Não solicitados no spec desta HU — nenhuma tarefa de teste incluída.

**Organization**: Esta HU tem uma única User Story (US1, P1) — todas as tarefas de implementação carregam o rótulo `[US1]`.

**Revisão de 2026-09-23**: canal trocado de WhatsApp Cloud API para a Bot API do Telegram (ver `research.md`). Tarefas renomeadas/ajustadas: T004 (credenciais), T006 (entidade nova `VinculoTelegram`), T010 (cliente HTTP), T014 (removida — não existe equivalente à janela de 24h/templates no Telegram), T015 (webhook). Numeração das demais tarefas preservada para não quebrar referências cruzadas já existentes em outras HUs (T026/T027 continuam corretas).

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Pode rodar em paralelo (arquivos diferentes, sem dependência de tarefa incompleta)
- **[US1]**: Tarefa da User Story 1 (única história desta HU)
- Caminhos de arquivo exatos incluídos em cada descrição

---

## Phase 1: Setup

**Purpose**: Estrutura inicial de pacotes/feature e infraestrutura de e-mail self-hosted

- [x] T001 Criar estrutura de pacotes `controller/`, `service/`, `channel/`, `repository/`, `model/` em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/`
- [x] T002 [P] Criar estrutura de pastas `components/`, `hooks/`, `services/`, `types/` em `mile_bag_app/src/features/motorista/mensageria/` (reaproveitar se já existir, criada por HU21) — estrutura criada (`components/`, `services/`; sem `hooks/`/`types/` próprios — tipos ficam em `mensagemService.ts`)
- [x] T003 [P] Adicionar serviço de e-mail self-hosted (Postfix + Dovecot) a `mile_bag_infra/docker-compose.yml` — **desvio**: em vez de `services/mail/`, o serviço `mail` (docker-mailserver) está no compose com `scripts/` de certificado, contas e truststore e `mail/config/`; é ambiente de DESENVOLVIMENTO (CA local, domínio `milebag.local`, sem MX/SPF/DKIM nem entrega à internet). Os dados usam volumes nomeados do Docker: em bind mount de NTFS o Dovecot/Postfix falham (`fstat ... dovecot-uidlist.tmp`, `queue file write error`)
- [x] T004 [P] Configurar credenciais de ambiente (token do bot do Telegram, obtido via `@BotFather`; segredo do webhook — `X-Telegram-Bot-Api-Secret-Token`; credenciais SMTP/IMAP) em `application-dev.yml`/`application-prod.yml`, nunca hardcoded (gate de parametrização) — setup mais simples que o original (WhatsApp Business exigia verificação comercial junto à Meta; criar um bot no Telegram não exige aprovação) — `milebag.telegram.*` e `milebag.mensageria.*` em `application.yml`, com `habilitado` começando falso (mesmo padrão de `milebag.smtp`/`milebag.imap`); valores reais (token, credenciais SMTP/IMAP) ainda não provisionados

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Persistência append-only e isolamento multi-tenant que bloqueiam a implementação da história

**⚠️ CRITICAL**: Nenhuma tarefa da Phase 3 pode começar antes desta fase estar completa

- [x] T005 Criar migração Flyway para as tabelas `mensagem` (`id`, `entrega_id` — FK, `autor`, `canal`, `tipo`, `conteudo`, `status_envio`, `criado_em`, `tipo_evento` — nullable) e `vinculo_telegram` (`id`, `entrega_id` — FK, UNIQUE; `chat_id`; `criado_em`) em `mile_bag_api/src/main/resources/db/migration/` — `V26__criar_tabelas_mensagem_e_vinculo_telegram.sql`
- [x] T006 [P] Criar entidades `Mensagem` e `VinculoTelegram` em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/model/`, sem setters após a criação (append-only, conforme `data-model.md`) — `VinculoTelegram` é nova nesta revisão, não existia na versão baseada em WhatsApp
- [x] T007 Adicionar política de Row Level Security para isolamento por tenant nas tabelas `mensagem` e `vinculo_telegram` (via junção com `entrega`), na mesma migração de T005 — **desvio**: `tenant_id` como coluna direta em cada tabela (preenchida automaticamente por `BaseEntity`/`TenantContext`, como toda outra tabela de negócio do projeto), não uma política via junção com `entrega` — mais simples e consistente com o padrão já usado em `trajeto`, `ajuste_viagem` etc.
- [x] T008 [P] Definir a interface real `MensagemService` (substituindo/implementando a interface já declarada por HU20 em `mile_bag_api/src/main/java/com/marillia/milebag/business/viagem/service/MensagemService.java`) — mover ou referenciar a partir de `business/mensagem/service/`, conforme a decisão de estrutura de pacotes de `plan.md` — **desvio**: a interface provisória de HU20 foi removida (não apenas movida/implementada) e substituída por uma classe concreta `business.mensagem.service.MensagemService`, injetada diretamente pelos consumidores (`ViagemService`, `ComprovanteEntregaService`, `OcorrenciaService`). A interface só se justificava por uma dependência circular (mesmo motivo de `SelecaoRotaProvider`); como `business/mensagem` não depende de volta de nenhum desses domínios, não há ciclo a quebrar, e uma classe concreta é o padrão já usado por todo outro serviço cross-domain do projeto (`FechamentoService`, `PainelEntregasService`)

**Checkpoint**: Fundação pronta — a User Story 1 pode ser implementada

---

## Phase 3: User Story 1 - Conversar com o passageiro sobre a entrega, sem usar o telefone pessoal (Priority: P1) 🎯 MVP

**Goal**: O motorista envia e recebe mensagens do passageiro numa única conversa por entrega, com escolha automática de canal, e o passageiro é notificado automaticamente nas cinco transições de estado definidas.

**Independent Test**: Com uma entrega com e-mail capturado, enviar uma mensagem manual, simular o passageiro tocando no link de convite e respondendo por Telegram, e simular uma resposta por e-mail — confirmar que ambas aparecem na mesma conversa; confirmar que uma entrega sem e-mail mostra o aviso correto.

### Implementation for User Story 1

- [x] T009 [P] [US1] Implementar `MensagemRepository` e `VinculoTelegramRepository`, sem métodos de atualização expostos (append-only), em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/repository/`
- [x] T010 [P] [US1] Implementar `TelegramClient`, cliente HTTP para a Bot API do Telegram (método `sendMessage`, texto livre — sem necessidade de templates), em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/channel/TelegramClient.java` (depende de T004) — `RestClient` do Spring (mesmo padrão de `GeocodingClient`/`RoutingClient`, `core/geo`), gated por `milebag.telegram.habilitado`
- [x] T011 [P] [US1] Implementar `EmailChannel`, envio via SMTP com `Reply-To` único por entrega e link de convite ao Telegram quando ainda não houver vínculo (FR-003a), e listener IMAP para recebimento, em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/channel/EmailChannel.java` (depende de T003, T004) — **desvio**: o listener IMAP ficou em `EmailInboundListener.java` (T016), não dentro de `EmailChannel.java` — `EmailChannel` cobre só o envio, espelhando a separação já existente entre `EmailSenderSmtp` (envio) e `BdoEmailListener` (recebimento, HU02); `EmailSender` (core/mail, HU15) ganhou suporte a `Reply-To`, reaproveitado aqui em vez de um novo cliente SMTP
- [x] T012 [US1] Implementar `MensagemService.enviarManual(entregaId, motoristaId, conteudo)`: resolve o(s) canal(is) disponível(is) a partir do e-mail do BDO e do `VinculoTelegram` da entrega (FR-003), chama `TelegramClient`/`EmailChannel`, persiste a `Mensagem` com `statusEnvio` resultante (FR-009); rejeita com `404` quando não houver e-mail capturado (FR-007) — em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/service/MensagemService.java` (depende de T009, T010, T011) — também aplica a checagem de dono (403) presente no `GET`, embora o contrato desta HU só liste 400/404 para o `POST` (consistência com o resto do sistema)
- [x] T013 [US1] Implementar `MensagemService.notificarAutomatica(entregaId, tipoEvento)` — a implementação real da interface já declarada por HU20 (T002 de `../HU20-registrar-marcos-progresso-entrega/tasks.md`), gerando `Mensagem` com `autor = SISTEMA`, `tipo = AUTOMATICA` (FR-005), sem falhar quando não houver contato disponível (no-op silencioso, mesmo comportamento já assumido por HU20) — depende de T012 — `tipoEvento` tipado como o novo enum `TipoEventoNotificacao` (`business/mensagem/model`), não `TipoCheckpoint` (HU20 usava esse como aproximação provisória)
- [x] ~~T014~~ removida nesta revisão — não existe equivalente, no Telegram, à janela de 24h/templates pré-aprovados do WhatsApp (`research.md`, item 4)
- [x] T015 [US1] Implementar endpoint `POST /api/v1/webhooks/telegram`, validando o cabeçalho `X-Telegram-Bot-Api-Secret-Token`, tratando `/start <entregaId>` como criação/confirmação de `VinculoTelegram` (associação exata, FR-003a) e mensagens livres como resolução pelo `chatId` de origem (vínculo em aberto mais recente — `research.md` item 3), sinalizando ambiguidade quando houver mais de um, em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/controller/TelegramWebhookController.java` (depende de T009, T010) — sem JWT nesta via: o tenant dono do recurso é resolvido tentando cada tenant conhecido (`TenantService.listarTodosOsIds`, novo método — tabela `tenant` não tem RLS, é o próprio registro de tenants); ambiguidade sinalizada por log estruturado (sem tela de conferência do administrador nesta HU) e resolvida de forma best-effort pelo vínculo mais recente
- [x] T016 [US1] Implementar o listener IMAP que consulta a caixa de entrada de e-mail, resolve o `entregaId` a partir do endereço de destino (`entrega-{id}@...`), e persiste a `Mensagem` recebida, em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/service/EmailInboundListener.java` (depende de T009, T011) — caixa IMAP própria (`milebag.mensageria.imap-*`, `MensageriaProperties`), distinta da caixa de BDO (`milebag.imap`, HU02) para os dois listeners não colidirem consumindo e-mails um do outro; mesma estratégia de resolução de tenant de T015
- [x] T017 [US1] Implementar endpoint `GET /api/v1/entregas/{entregaId}/mensagens` (conversa completa + `contatoDisponivel: { telegram, email }`) em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/controller/MensagemController.java` (depende de T009)
- [x] T018 [US1] Implementar endpoint `POST /api/v1/entregas/{entregaId}/mensagens` (envio manual) em `MensagemController.java` (depende de T012)
- [x] T019 [P] [US1] Implementar `Conversa.tsx` (linha do tempo de mensagens manuais e automáticas) em `mile_bag_app/src/features/motorista/mensageria/components/Conversa.tsx` — `Conversa.tsx` **validado no navegador contra a API real (2026-09-24)**: atualiza a cada 10 s; o servidor grava uma `Mensagem` por canal e a tela agrupa o mesmo texto do mesmo autor (janela de 60 s) em um balão com a lista de canais; falha de canal aparece em vermelho
- [x] T020 [P] [US1] Implementar `CampoMensagem.tsx` (campo de texto + botão de envio, mínimo de toques — RI02/RI12) em `mile_bag_app/src/features/motorista/mensageria/components/CampoMensagem.tsx` — `CampoMensagem.tsx` validado; **desvio**: exige conexão (HU08 não tem evento de mensagem)
- [x] T021 [P] [US1] Implementar `AvisoSemContato.tsx` (aviso claro quando não há e-mail — FR-006) em `mile_bag_app/src/features/motorista/mensageria/components/AvisoSemContato.tsx` — `AvisoSemContato.tsx` validado com um BDO sem e-mail
- [x] T022 [US1] Implementar chamadas de API (consultar conversa, enviar mensagem) em `mile_bag_app/src/features/motorista/mensageria/services/mensagemService.ts` (depende de T017, T018) — `mensagemService.ts` (`consultarConversa`, `enviarMensagem`)
- [x] T023 [US1] Integrar `Conversa.tsx`, `CampoMensagem.tsx` e `AvisoSemContato.tsx` (condicionado a `contatoDisponivel`) na tela de detalhe da entrega (`DetalheEntrega.tsx`, HU19, `mile_bag_app/src/features/motorista/painel-entregas/components/DetalheEntrega.tsx`) — depende de T019–T022 — integrado em `DetalheEntrega.tsx`, na seção "Contato com o passageiro", ao lado do botão Ligar; com SMTP desabilitado as mensagens ficam `FALHOU` e a tela mostra "E-mail (falhou)" — não foi provado com SMTP/IMAP/Telegram reais

**Checkpoint**: A User Story 1 está funcional e testável de forma independente

---

## Phase Final: Polish & Cross-Cutting Concerns

- [x] T024 [P] Adicionar logging estruturado de cada envio/recebimento de mensagem, incluindo falhas de envio e ambiguidades de associação (T015), em `mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/service/MensagemService.java`
- [ ] T025 Executar a validação de `quickstart.md` desta HU (`mile_bag_documentacao/specs/HU18-trocar-mensagens-passageiro/quickstart.md`) — **parcial**: os cenários de envio/recebimento/ambiguidade foram exercitados por 15 testes unitários (Mockito) em `MensagemServiceTest` (103/103 testes verdes, incluindo a migração `V26` via `TenantIsolationTest`/Testcontainers); **validado contra API, PostgreSQL e Postfix+Dovecot reais em 2026-09-24**: envio por SMTP (STARTTLS + autenticação) com `Reply-To entrega-{id}@mensagens.milebag.local` e link de convite ao Telegram, entrega na caixa do passageiro, resposta do passageiro lida por IMAP e gravada como `PASSAGEIRO/EMAIL/RECEBIDA`. Telegram só contra um servidor FALSO (`mile_bag_infra/scripts/fake-telegram.cjs`): webhook com segredo errado (401) e certo (200), `/start <entregaId>` vinculando o chat, mensagem livre do passageiro e envio do motorista pelos dois canais. **preparo do bot real**: `mile_bag_infra/scripts/telegram-webhook.sh` valida o token (`getMe`), registra o webhook com o segredo e confere (`getWebhookInfo`); testado só contra o servidor falso (URL `http` recusada, segredo gerado ou informado, `status`, `remover`) — o passo a passo com o `@BotFather` e o túnel HTTPS está no README do infra. **não provado**: o bot do Telegram de verdade (exige conta no `@BotFather` e HTTPS público para o webhook), entrega a provedores reais de e-mail, ambiguidade de vínculo com vários passageiros. **defeitos achados ao rodar de verdade**: `close()` do `Folder` no `finally` dos dois listeners IMAP lançava `IllegalStateException` e escondia o erro real (agora só fecha se aberto); o token do bot era codificado como `%3A` no caminho da Bot API (agora `:` literal, coberto por `TelegramClientTest`)
- [x] T026 Substituir `NoOpMensagemService` (HU20, `../HU20-registrar-marcos-progresso-entrega/tasks.md` T003) pela implementação real de T013 na injeção de dependência de `ViagemService` — conforme já previsto em HU20/tasks.md T011 — **desvio**: `NoOpMensagemService` e a interface provisória foram removidas por completo (não substituídas por uma nova implementação da mesma interface) — ver T008
- [x] T027 Adicionar as chamadas de integração pendentes em outras HUs já implementadas: `ViagemService.iniciarViagem` (HU04) → `notificarAutomatica(..., VIAGEM_INICIADA)`; `ComprovanteService.registrarComprovante` (HU06) → `notificarAutomatica(..., COMPROVANTE_REGISTRADO)`; `OcorrenciaService.registrarOcorrencia` (HU07) → `notificarAutomatica(..., OCORRENCIA_REGISTRADA)` — depende de T013 — as três chamadas protegidas por `try/catch` no chamador (nunca bloqueiam o fluxo principal), mesmo padrão já estabelecido em `ViagemService.registrarCheckpoint` por HU20

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: sem dependências — pode começar imediatamente
- **Foundational (Phase 2)**: depende da conclusão do Setup — bloqueia a User Story 1
- **User Story 1 (Phase 3)**: depende da conclusão da Phase 2 e de HU01 já implementada
- **Polish (Final Phase)**: depende da conclusão da User Story 1; T026/T027 dependem também de HU20/HU04/HU06/HU07 já implementadas

### Within User Story 1

- Repositório e canais (T009–T011) antes do serviço de orquestração (T012, T013)
- Serviço (T012, T013) antes dos endpoints (T017, T018) e do webhook (T015, T016)
- Componentes de UI (T019–T021) podem ser feitos em paralelo ao back-end, mas a integração (T022, T023) depende dos contratos de API já implementados

### Parallel Opportunities

- T002, T003, T004 (Setup) podem rodar em paralelo com T001
- T010 e T011 (canais Telegram e e-mail) podem rodar em paralelo entre si
- T019, T020, T021 (componentes de UI) podem rodar em paralelo entre si e com o back-end

---

## Parallel Example: User Story 1

```bash
# Canais de comunicação em paralelo:
Task: "Implementar TelegramClient em mile_bag_api/.../business/mensagem/channel/TelegramClient.java"
Task: "Implementar EmailChannel em mile_bag_api/.../business/mensagem/channel/EmailChannel.java"

# Componentes de front-end em paralelo:
Task: "Implementar Conversa.tsx em mile_bag_app/.../mensageria/components/"
Task: "Implementar CampoMensagem.tsx em mile_bag_app/.../mensageria/components/"
```

---

## Implementation Strategy

### MVP (única User Story desta HU)

1. Completar Phase 1: Setup
2. Completar Phase 2: Foundational (bloqueia a história)
3. Completar Phase 3: User Story 1
4. **Parar e validar**: rodar `quickstart.md` desta HU de forma isolada (requer HU01 já validada; bot de teste do Telegram e servidor de e-mail configurados)
5. Completar Phase Final, incluindo T026/T027 — só nesse momento a notificação automática de HU20 (e os hooks de HU04/HU06/HU07) passam a funcionar de ponta a ponta
6. Entregar/demonstrar

### Observação

Esta HU fecha um ciclo de dependências cruzadas aberto por HU20: a interface `MensagemService` e sua implementação no-op (`../HU20-registrar-marcos-progresso-entrega/tasks.md` T002/T003) existiam justamente para que HU20 não ficasse bloqueada esperando esta HU. T026/T027 são o ponto em que essa dívida técnica intencional é resolvida.

---

## Notes

- `[P]` = arquivos diferentes, sem dependências entre si
- `[US1]` mapeia a tarefa à única história desta HU, para rastreabilidade
- Sem tarefas de teste (não solicitadas no spec desta HU)
- Fazer commit após cada tarefa ou grupo lógico de tarefas
- Parar no checkpoint da Phase 3 para validar a história isoladamente antes de completar a Phase Final (integração com HU04/HU06/HU07/HU20)
