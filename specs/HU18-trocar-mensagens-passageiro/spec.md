# Feature Specification: HU18 — Trocar mensagens com o passageiro

**Feature Branch**: `HU18-trocar-mensagens-passageiro`

**Created**: 2026-09-08

**Spec-kit gerado em**: 2026-09-09

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU18-trocar-mensagens-passageiro.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF17), `../../requisitos/02-requisitos-nao-funcionais.md` (RNF08, exceção), `../../requisitos/04-regras-dominio.md` (RD02, RD14), `../../requisitos/05-regras-interface.md` (RI12). Spec guarda-chuva: `../001-milebag-user-stories/spec.md` (fora da consolidação — ver `../../README.md`). Depende de HU01 (`../HU01-capturar-bdo-por-fotografia/`, origem do telefone/e-mail do passageiro). Consumida por HU20 (`../HU20-registrar-marcos-progresso-entrega/`, que dispara notificação a cada marco de progresso) e referenciada por HU21 (`../HU21-ligar-diretamente-passageiro/`, que reserva o mesmo espaço de interface).

**Nota de origem**: RF17/RD14/RI12 e a exclusão de escopo revisada (RN12) foram definidas em sessão de trabalho de 2026-09-08, a partir de `../../evidencias/pesquisa-entregadores.md` (itens 16, 27, 33, 36) e `../../evidencias/reclame-aqui-pack-and-go.md` (reclamações sobre horário de entrega não avisado). O canal técnico (WhatsApp Cloud API + e-mail) e o conjunto completo de eventos que disparam notificação automática — ambos deixados como pendência nessa sessão — foram confirmados em 2026-09-09, ao gerar este spec-kit (ver `research.md` e `sessao/2026-09-09.md`).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Conversar com o passageiro sobre a entrega, sem usar o telefone pessoal (Priority: P1)

Como motorista, eu quero enviar e receber mensagens do passageiro por WhatsApp e/ou e-mail, vinculadas à entrega que estou fazendo, incluindo avisos automáticos de status, para que eu não precise usar meu WhatsApp ou telefone pessoal para resolver imprevistos da entrega, e o passageiro fique informado sem que eu precise ligar.

**Why this priority**: Única User Story desta HU. Responde diretamente ao maior ponto de atrito identificado nas pesquisas de campo: motoristas já usam telefone pessoal para isso hoje (`../../evidencias/pesquisa-entregadores.md`, item 16, frequência 5/5), e passageiros reclamam de horário de entrega não avisado (`../../evidencias/reclame-aqui-pack-and-go.md`).

**Independent Test**: Pode ser testado com uma entrega cujo BDO tem telefone e/ou e-mail do passageiro capturados (HU01): o motorista envia uma mensagem manual, o passageiro responde pelo canal usado (WhatsApp ou e-mail), e a resposta aparece na mesma conversa da entrega.

**Acceptance Scenarios**:

1. **Given** que estou vendo a tela de uma entrega com telefone do passageiro capturado (RD02), **When** abro a conversa dessa entrega, **Then** vejo uma única linha do tempo com mensagens manuais e notificações automáticas, sem misturar mensagens de outras entregas.
2. **Given** que estou vendo a conversa, **When** envio uma mensagem de texto, **Then** o sistema a entrega pelo canal disponível — WhatsApp se houver telefone, e-mail se houver e-mail, os dois se ambos existirem — sem eu precisar escolher o canal manualmente.
3. **Given** que enviei ou o sistema notificou automaticamente o passageiro, **When** ele responde pelo próprio WhatsApp ou cliente de e-mail (sem ter conta no sistema), **Then** a resposta aparece na mesma conversa da entrega.
4. **Given** que a viagem da entrega muda de estado (iniciada, a caminho, chegada, comprovante registrado, ou ocorrência registrada — RD05), **When** essa transição acontece, **Then** o sistema registra e envia automaticamente uma notificação correspondente na mesma conversa, sem ação do motorista.
5. **Given** que a entrega não tem telefone nem e-mail do passageiro capturados no BDO, **When** abro a conversa dessa entrega, **Then** vejo um aviso claro de que não há contato disponível, não uma conversa vazia que pareça um erro.
6. **Given** que uma mensagem foi enviada a um passageiro há mais de 24 horas sem ele ter respondido antes, **When** o motorista ou o sistema tenta enviar uma nova mensagem por WhatsApp, **Then** o sistema usa um modelo de mensagem pré-aprovado pela Meta (obrigatório fora da janela de 24h da API do WhatsApp Business), e não texto livre.

### Edge Cases

- O que acontece se o passageiro responder por WhatsApp a uma entrega que já foi encerrada (comprovante ou ocorrência antiga)? A mensagem ainda é recebida e associada à conversa daquela entrega (histórico), mas o motorista não tem mais nenhuma ação pendente ali — a conversa fica disponível só para consulta.
- O que acontece se dois passageiros diferentes tiverem, por coincidência, o mesmo número de telefone (ex.: número corporativo/de terceiros informado ao BDO)? Uma mensagem recebida é associada à entrega mais recente ainda não encerrada com aquele telefone; se houver mais de uma em aberto, o sistema sinaliza a ambiguidade para conferência (ver `research.md`).
- O que acontece se o passageiro responder por e-mail usando um endereço diferente do capturado no BDO (ex.: encaminhou para outra pessoa)? Como o endereço de resposta (`Reply-To`) é único por entrega, a resposta ainda chega associada corretamente, independentemente de quem respondeu.
- O que acontece se o motorista tentar enviar uma mensagem manual e nenhum canal estiver disponível (Edge Case do HU18.md)? O sistema impede o envio e mostra o aviso de "sem contato disponível" (mesmo aviso do Acceptance Scenario 5).
- O que acontece se o WhatsApp Cloud API estiver fora do ar ou rejeitar o envio (erro da Meta)? A mensagem fica registrada com status de falha de envio, visível ao motorista, sem impedir o restante do app de funcionar (mesmo princípio de não bloquear por falha de serviço externo já usado em RI05/HU08).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST exibir, para cada entrega, uma única conversa com o passageiro, combinando mensagens manuais e notificações automáticas numa mesma linha do tempo, independentemente de quantos canais (WhatsApp, e-mail) foram usados.
- **FR-002**: O sistema MUST permitir que o motorista envie uma mensagem de texto livre a partir da tela da entrega, com o mínimo de toques possível (RI02, RI12).
- **FR-003**: O sistema MUST escolher automaticamente o canal de envio — WhatsApp quando houver telefone, e-mail quando houver e-mail, ambos quando os dois estiverem disponíveis (RD02, RD14) — sem exigir escolha manual do motorista.
- **FR-004**: O sistema MUST receber e associar à conversa da entrega correta as respostas do passageiro, enviadas pelo WhatsApp ou e-mail que ele já usa, sem exigir conta, senha ou instalação de aplicativo (RI12, RD14).
- **FR-005**: O sistema MUST registrar e enviar automaticamente uma notificação ao passageiro, na mesma conversa, a cada uma das seguintes transições de estado da entrega (RD05): viagem iniciada (HU04), marco "a caminho do endereço" (HU20), marco "chegada no endereço" (HU20), comprovante de entrega registrado (HU06), e ocorrência registrada/BDO reaberto (HU07).
- **FR-006**: O sistema MUST exibir um aviso claro, em vez de uma conversa vazia, quando a entrega não tiver telefone nem e-mail do passageiro capturados (RD02).
- **FR-007**: O sistema MUST impedir o envio de mensagem manual quando não houver nenhum canal disponível para aquela entrega.
- **FR-008**: O sistema MUST usar um modelo de mensagem pré-aprovado (template) ao enviar por WhatsApp fora da janela de 24 horas desde a última mensagem do passageiro — restrição da própria API do WhatsApp Business (Acceptance Scenario 6, ver `research.md`).
- **FR-009**: O sistema MUST registrar o status de entrega de cada mensagem (enviada, falhou), visível ao motorista, sem bloquear o restante do app quando o envio falhar.
- **FR-010**: O sistema MUST usar um único número de WhatsApp Business e um único domínio de e-mail de envio para toda a plataforma — não um número/domínio por tenant — para não contrariar RN09 (provisionamento de tenant sem implantação dedicada).

### Key Entities

- **Mensagem** (RD14, `../../requisitos/04-regras-dominio.md`): já definida — autor (motorista, passageiro ou sistema), canal (WhatsApp ou e-mail), conteúdo, data/hora, tipo (manual ou automática), sempre vinculada a uma Entrega.
- **Entrega**: já definida em HU02 — fonte do telefone/e-mail do passageiro (via BDO, RD02) e das transições de estado que disparam notificação (RD05).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O motorista consegue enviar uma mensagem ao passageiro em uma única tela, sem escolher canal manualmente.
- **SC-002**: Toda entrega com telefone ou e-mail capturado tem uma conversa funcional; toda entrega sem nenhum dos dois mostra o aviso de "sem contato disponível", nunca uma tela vazia sem explicação.
- **SC-003**: 100% das cinco transições de estado listadas em FR-005 geram uma notificação automática quando há contato disponível.
- **SC-004**: Uma resposta do passageiro chega à conversa correta da entrega em praticamente todos os casos — falhas de associação (Edge Cases) ficam sinalizadas para conferência, nunca silenciosamente perdidas ou associadas à entrega errada sem aviso.

## Assumptions

- **Canal técnico confirmado em 2026-09-09**: WhatsApp Cloud API (Meta) + e-mail próprio (self-hosted, SMTP/IMAP) — ver `research.md` para as alternativas descartadas e a justificativa completa. Isso resolve a pendência registrada em `../../sessao/2026-09-08.md`.
- **Conjunto de eventos notificados confirmado em 2026-09-09**: além dos citados literalmente em RF17 ("saiu para entrega", comprovante), inclui os marcos de progresso de HU20 e a ocorrência de não entrega (HU07) — interpretação do "ex.:" (lista não exaustiva) de RF17, motivada por essa ser a transição mais citada nas reclamações de campo (`../../evidencias/reclame-aqui-pack-and-go.md`).
- O conteúdo das notificações automáticas (texto exato de cada uma) não é especificado nesta HU em detalhe — fica como responsabilidade de implementação, com liberdade de redação, desde que identifique a entrega e o evento.
- Não há requisito de o motorista poder apagar ou editar uma mensagem já enviada (RD14 não menciona isso) — mensagens são um registro permanente, como o restante do histórico do sistema.
- Fora do escopo desta HU (herdado de `../../HUs/motorista/HU18-trocar-mensagens-passageiro.md`): ligação de voz (ver HU21, que é uma HU separada e não depende desta), chamada em vídeo, avaliação do motorista pelo passageiro, e qualquer recurso que exija o passageiro ter conta no sistema.
