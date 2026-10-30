# Feature Specification: HU18 — Trocar mensagens com o passageiro

**Feature Branch**: `HU18-trocar-mensagens-passageiro`

**Created**: 2026-09-08

**Spec-kit gerado em**: 2026-09-09

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU18-trocar-mensagens-passageiro.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF17), `../../requisitos/02-requisitos-nao-funcionais.md` (RNF08, exceção), `../../requisitos/04-regras-dominio.md` (RD02, RD14), `../../requisitos/05-regras-interface.md` (RI12). Spec guarda-chuva: `../001-milebag-user-stories/spec.md` (fora da consolidação — ver `../../README.md`). Depende de HU01 (`../HU01-capturar-bdo-por-fotografia/`, origem do telefone/e-mail do passageiro). Consumida por HU20 (`../HU20-registrar-marcos-progresso-entrega/`, que dispara notificação a cada marco de progresso) e referenciada por HU21 (`../HU21-ligar-diretamente-passageiro/`, que reserva o mesmo espaço de interface).

**Nota de origem**: RF17/RD14/RI12 e a exclusão de escopo revisada (RN12) foram definidas em sessão de trabalho de 2026-09-08, a partir de `../../evidencias/pesquisa-entregadores.md` (itens 16, 27, 33, 36) e `../../evidencias/reclame-aqui-pack-and-go.md` (reclamações sobre horário de entrega não avisado). O canal técnico e o conjunto completo de eventos que disparam notificação automática — ambos deixados como pendência nessa sessão — foram confirmados em 2026-09-09, ao gerar este spec-kit (ver `research.md` e `sessao/2026-09-09.md`).

**Revisão de 2026-09-23**: canal de mensageria instantânea trocado de WhatsApp Cloud API para a API de bots do Telegram, para manter RNF08 (orçamento zerado) sem exceção de custo, só de licenciamento — ver `research.md` para a decisão completa e `sessao/2026-09-23.md`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Conversar com o passageiro sobre a entrega, sem usar o telefone pessoal (Priority: P1)

Como motorista, eu quero enviar e receber mensagens do passageiro por Telegram e/ou e-mail, vinculadas à entrega que estou fazendo, incluindo avisos automáticos de status, para que eu não precise usar meu WhatsApp ou telefone pessoal para resolver imprevistos da entrega, e o passageiro fique informado sem que eu precise ligar.

**Why this priority**: Única User Story desta HU. Responde diretamente ao maior ponto de atrito identificado nas pesquisas de campo: motoristas já usam telefone pessoal para isso hoje (`../../evidencias/pesquisa-entregadores.md`, item 16, frequência 5/5), e passageiros reclamam de horário de entrega não avisado (`../../evidencias/reclame-aqui-pack-and-go.md`).

**Independent Test**: Pode ser testado com uma entrega cujo BDO tem e-mail do passageiro capturado (HU01): o motorista envia uma mensagem manual, o sistema entrega o convite ao Telegram por e-mail, o passageiro toca nele e responde pelo Telegram (ou responde diretamente pelo e-mail), e a resposta aparece na mesma conversa da entrega.

**Acceptance Scenarios**:

1. **Given** que estou vendo a tela de uma entrega com e-mail do passageiro capturado (RD02), **When** abro a conversa dessa entrega, **Then** vejo uma única linha do tempo com mensagens manuais e notificações automáticas, sem misturar mensagens de outras entregas.
2. **Given** que estou vendo a conversa, **When** envio uma mensagem de texto, **Then** o sistema a entrega por e-mail (sempre, quando capturado) e por Telegram assim que o passageiro tiver iniciado aquela conversa — sem eu precisar escolher o canal manualmente.
3. **Given** que enviei ou o sistema notificou automaticamente o passageiro pela primeira vez nesta entrega, **When** o e-mail chega a ele, **Then** ele contém um link que abre uma conversa no Telegram com o bot da plataforma, já vinculada a esta entrega, sem exigir cadastro nem senha.
4. **Given** que enviei ou o sistema notificou automaticamente o passageiro, **When** ele responde pelo próprio Telegram (após iniciar a conversa) ou cliente de e-mail (sem ter conta no sistema), **Then** a resposta aparece na mesma conversa da entrega.
5. **Given** que a viagem da entrega muda de estado (iniciada, a caminho, chegada, comprovante registrado, ou ocorrência registrada — RD05), **When** essa transição acontece, **Then** o sistema registra e envia automaticamente uma notificação correspondente na mesma conversa, sem ação do motorista.
6. **Given** que a entrega não tem e-mail do passageiro capturado no BDO, **When** abro a conversa dessa entrega, **Then** vejo um aviso claro de que não há contato disponível, não uma conversa vazia que pareça um erro — sem e-mail não há como convidar o passageiro ao Telegram (RD02).

### Edge Cases

- O que acontece se o passageiro responder por Telegram a uma entrega que já foi encerrada (comprovante ou ocorrência antiga)? A mensagem ainda é recebida e associada à conversa daquela entrega (histórico), mas o motorista não tem mais nenhuma ação pendente ali — a conversa fica disponível só para consulta.
- O que acontece se o passageiro tiver duas ou mais entregas em aberto simultaneamente e responder pelo Telegram sem tocar em um novo link de convite (ex.: continuando uma conversa já iniciada)? A mensagem é associada à entrega em aberto mais recente vinculada àquele `chat_id`; se houver mais de uma, o sistema sinaliza a ambiguidade para conferência (ver `research.md`, item 3).
- O que acontece se o passageiro responder por e-mail usando um endereço diferente do capturado no BDO (ex.: encaminhou para outra pessoa)? Como o endereço de resposta (`Reply-To`) é único por entrega, a resposta ainda chega associada corretamente, independentemente de quem respondeu.
- O que acontece se o motorista tentar enviar uma mensagem manual e nenhum canal estiver disponível (Edge Case do HU18.md)? O sistema impede o envio e mostra o aviso de "sem contato disponível" (mesmo aviso do Acceptance Scenario 6).
- O que acontece se a API de bots do Telegram estiver fora do ar ou rejeitar o envio? A mensagem fica registrada com status de falha de envio, visível ao motorista, sem impedir o restante do app de funcionar (mesmo princípio de não bloquear por falha de serviço externo já usado em RI05/HU08) — o e-mail equivalente, quando aplicável, ainda é tentado normalmente (os dois canais falham de forma independente).
- O que acontece se o passageiro nunca tocar no link de convite recebido por e-mail? O canal Telegram permanece indisponível para aquela entrega indefinidamente — a conversa continua funcional só por e-mail, e o convite pode ser reenviado a cada nova notificação automática (mesmo link, mesmo `entregaId`) sem efeito colateral.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST exibir, para cada entrega, uma única conversa com o passageiro, combinando mensagens manuais e notificações automáticas numa mesma linha do tempo, independentemente de quantos canais (Telegram, e-mail) foram usados.
- **FR-002**: O sistema MUST permitir que o motorista envie uma mensagem de texto livre a partir da tela da entrega, com o mínimo de toques possível (RI02, RI12).
- **FR-003**: O sistema MUST escolher automaticamente o canal de envio — e-mail sempre que capturado (RD02), Telegram assim que o passageiro tiver iniciado a conversa daquela entrega (RD14), ambos quando os dois estiverem disponíveis — sem exigir escolha manual do motorista.
- **FR-003a**: O sistema MUST incluir, em toda mensagem enviada por e-mail para uma entrega cujo Telegram ainda não foi iniciado pelo passageiro, um link de convite (`https://t.me/<bot>?start=<entregaId>`) que, ao ser tocado, abre uma conversa no Telegram já vinculada a esta entrega (research.md, item 3).
- **FR-004**: O sistema MUST receber e associar à conversa da entrega correta as respostas do passageiro, enviadas pelo Telegram ou e-mail que ele já usa, sem exigir conta, senha ou instalação de aplicativo próprio do sistema (RI12, RD14).
- **FR-005**: O sistema MUST registrar e enviar automaticamente uma notificação ao passageiro, na mesma conversa, a cada uma das seguintes transições de estado da entrega (RD05): viagem iniciada (HU04), marco "a caminho do endereço" (HU20), marco "chegada no endereço" (HU20), comprovante de entrega registrado (HU06), e ocorrência registrada/BDO reaberto (HU07).
- **FR-006**: O sistema MUST exibir um aviso claro, em vez de uma conversa vazia, quando a entrega não tiver e-mail do passageiro capturado (RD02) — sem e-mail não há via de convite ao Telegram, então nenhum canal fica disponível.
- **FR-007**: O sistema MUST impedir o envio de mensagem manual quando não houver nenhum canal disponível para aquela entrega.
- ~~**FR-008**~~: removido nesta revisão — a janela de 24h e os modelos pré-aprovados eram restrição exclusiva da WhatsApp Business API; a API de bots do Telegram não tem equivalente (ver `research.md`, item 4).
- **FR-009**: O sistema MUST registrar o status de entrega de cada mensagem (enviada, falhou), visível ao motorista, sem bloquear o restante do app quando o envio falhar.
- **FR-009a**: A falha de envio MUST ser legível em qualquer balão da conversa (indica qual canal não enviou). Quando uma mensagem do motorista não chega por nenhum canal, o motorista MUST poder reenviá-la com um toque ("Enviar de novo"); se chegou por pelo menos um canal, o reenvio não é oferecido, para não duplicar a mensagem ao passageiro.
- **FR-010**: O sistema MUST usar um único bot do Telegram e um único domínio de e-mail de envio para toda a plataforma — não um bot/domínio por tenant — para não contrariar RN09 (provisionamento de tenant sem implantação dedicada).

### Key Entities

- **Mensagem** (RD14, `../../requisitos/04-regras-dominio.md`): já definida — autor (motorista, passageiro ou sistema), canal (Telegram ou e-mail), conteúdo, data/hora, tipo (manual ou automática), sempre vinculada a uma Entrega.
- **Entrega**: já definida em HU02 — fonte do e-mail do passageiro (via BDO, RD02) e das transições de estado que disparam notificação (RD05).
- **VinculoTelegram** (novo nesta revisão, ver `data-model.md`): liga o `chat_id` do Telegram a uma Entrega, criado no primeiro `/start` recebido a partir do link de convite daquela entrega.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O motorista consegue enviar uma mensagem ao passageiro em uma única tela, sem escolher canal manualmente.
- **SC-002**: Toda entrega com e-mail capturado tem uma conversa funcional (ao menos por e-mail, com Telegram disponível assim que o convite for aceito); toda entrega sem e-mail mostra o aviso de "sem contato disponível", nunca uma tela vazia sem explicação.
- **SC-003**: 100% das cinco transições de estado listadas em FR-005 geram uma notificação automática quando há contato disponível.
- **SC-004**: Uma resposta do passageiro chega à conversa correta da entrega em praticamente todos os casos — falhas de associação (Edge Cases) ficam sinalizadas para conferência, nunca silenciosamente perdidas ou associadas à entrega errada sem aviso.

## Assumptions

- **Canal técnico confirmado em 2026-09-09, revisado em 2026-09-23**: API de bots do Telegram + e-mail próprio (self-hosted, SMTP/IMAP) como via de mensageria e convite — ver `research.md` para as alternativas descartadas e a justificativa completa. Isso resolve a pendência registrada em `../../sessao/2026-09-08.md`; a revisão de 2026-09-23 troca o canal instantâneo original (WhatsApp) sem reabrir essa pendência.
- **Conjunto de eventos notificados confirmado em 2026-09-09**: além dos citados literalmente em RF17 ("saiu para entrega", comprovante), inclui os marcos de progresso de HU20 e a ocorrência de não entrega (HU07) — interpretação do "ex.:" (lista não exaustiva) de RF17, motivada por essa ser a transição mais citada nas reclamações de campo (`../../evidencias/reclame-aqui-pack-and-go.md`).
- O conteúdo das notificações automáticas (texto exato de cada uma) não é especificado nesta HU em detalhe — fica como responsabilidade de implementação, com liberdade de redação, desde que identifique a entrega e o evento.
- Não há requisito de o motorista poder apagar ou editar uma mensagem já enviada (RD14 não menciona isso) — mensagens são um registro permanente, como o restante do histórico do sistema.
- Fora do escopo desta HU (herdado de `../../HUs/motorista/HU18-trocar-mensagens-passageiro.md`): ligação de voz (ver HU21, que é uma HU separada e não depende desta), chamada em vídeo, avaliação do motorista pelo passageiro, e qualquer recurso que exija o passageiro ter conta no sistema.
