# Fase 1 — Modelo de Dados: HU18

**Feature**: [spec.md](./spec.md)

**Revisão de 2026-09-23**: canal `WHATSAPP` renomeado para `TELEGRAM`; nova entidade `VinculoTelegram` (não existia na versão original, baseada em telefone) — ver `research.md`, item 3.

## Entidade: Mensagem

Representa RD14 (`../../requisitos/04-regras-dominio.md`). Registro aditivo — nunca atualizado nem apagado após a criação.

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `id` | identificador | sim | — |
| `entregaId` | referência a Entrega | sim | Uma mensagem nunca existe desvinculada de uma entrega (RD14) |
| `autor` | enum: `MOTORISTA`, `PASSAGEIRO`, `SISTEMA` | sim | `SISTEMA` para notificações automáticas (FR-005) |
| `canal` | enum: `TELEGRAM`, `EMAIL` | sim | Determinado pelo contato disponível na entrega no momento do envio (RD02, RD14); para mensagens recebidas, é o canal pelo qual chegaram |
| `tipo` | enum: `MANUAL`, `AUTOMATICA` | sim | `AUTOMATICA` só quando `autor = SISTEMA` |
| `conteudo` | texto | sim | Texto livre (manual) ou o texto do evento (automática) — sem restrição de formato, diferente da versão original (que previa `template` para o WhatsApp fora da janela de 24h; não existe mais, ver `research.md` item 4) |
| `statusEnvio` | enum: `ENVIADA`, `FALHOU`, `RECEBIDA` | sim | `RECEBIDA` para mensagens vindas do passageiro; `ENVIADA`/`FALHOU` para as que o sistema tentou enviar (FR-009) |
| `criadoEm` | data/hora | sim | — |
| `tipoEvento` | enum, nulo se `tipo = MANUAL` | condicional | Um dos cinco eventos de FR-005 (`VIAGEM_INICIADA`, `A_CAMINHO`, `CHEGADA`, `COMPROVANTE_REGISTRADO`, `OCORRENCIA_REGISTRADA`) |

**Validações**:
- `entregaId` MUST sempre estar preenchido — nenhuma mensagem "solta".
- Nenhuma operação de UPDATE ou DELETE é exposta para `Mensagem` — é sempre um novo registro (mesmo princípio de HU17/`AjusteViagem` e de HU04/`CalculoRota`/`CheckpointGps`, todos append-only).
- `canal` só pode ser `EMAIL` se a entrega tiver e-mail capturado (RD02); só pode ser `TELEGRAM` se já existir um `VinculoTelegram` para a entrega (ver abaixo) — nunca um canal sem o contato/vínculo correspondente.

**Relacionamentos**: `Mensagem` N:1 `Entrega`. Não referencia `Trajeto` (HU04) diretamente — o disparo automático (FR-005) é acionado pelos serviços de HU04/HU06/HU07/HU20 via `MensagemService.notificarAutomatica`, mas a `Mensagem` resultante só carrega o `entregaId`.

## Entidade: VinculoTelegram (nova nesta revisão)

Liga um `chat_id` do Telegram a uma Entrega — criado no primeiro `/start <entregaId>` recebido pelo webhook do bot (FR-003a, `research.md` item 3). Sem ele, o canal `TELEGRAM` não está disponível para a entrega (`contatoDisponivel.telegram = false`).

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `id` | identificador | sim | — |
| `entregaId` | referência a Entrega | sim | Uma entrega tem no máximo um vínculo (criado uma única vez, no primeiro `/start`) |
| `chatId` | identificador do Telegram (inteiro, conforme a Bot API) | sim | Usado em toda chamada `sendMessage` subsequente para esta entrega |
| `criadoEm` | data/hora | sim | Momento em que o passageiro tocou no convite e iniciou a conversa |

**Validações**:
- Um `entregaId` só pode ter um `VinculoTelegram` (chave única) — um novo `/start` para a mesma entrega (ex.: o passageiro toca no link de novo) não cria um segundo registro, apenas confirma o vínculo já existente.
- Um `chatId` pode aparecer em mais de um `VinculoTelegram` (mesmo passageiro, entregas diferentes) — é justamente esse cenário que gera a ambiguidade de associação descrita no Edge Case do `spec.md` e em `research.md`, item 3, quando uma mensagem chega sem um novo `/start`.

**Relacionamentos**: `VinculoTelegram` 1:1 `Entrega` (no máximo um por entrega); N:1 implícito no sentido inverso (um `chatId` pode se repetir em várias entregas do mesmo passageiro).

## Resposta agregada: contatoDisponivel (não é uma tabela — parte do contrato de leitura)

| Campo | Descrição |
|---|---|
| `email` | `true` quando a entrega tem e-mail capturado no BDO (RD02) |
| `telegram` | `true` quando existe um `VinculoTelegram` para a entrega — diferente de `email`, não é um campo estático do BDO, é um estado que muda quando o passageiro toca no convite |

## Endereçamento por canal (não são campos persistidos, mas parte da regra de negócio)

- **Telegram**: identificado pelo `chatId` do `VinculoTelegram` da entrega (não existe até o primeiro `/start`). Recebimento de uma mensagem sem um novo `/start` associa pelo `chatId` → entrega em aberto mais recente vinculada a ele (ver `research.md`, item 3).
- **E-mail**: cada entrega tem um endereço de resposta único, derivado do `entregaId` (ex.: `entrega-{entregaId}@mensagens.<domínio-da-plataforma>`), usado como `Reply-To` em todo envio — não é um campo armazenado em `Entrega`, é calculado a partir do `id` já existente. Também carrega o link de convite ao Telegram (`https://t.me/<bot>?start=<entregaId>`) enquanto `VinculoTelegram` não existir para a entrega.

## Efeito colateral em outras HUs (não modificado por esta HU, apenas consumido)

- **HU04** (`ViagemService.iniciarViagem`) chama `MensagemService.notificarAutomatica(entregaId, VIAGEM_INICIADA)`.
- **HU20** (`ViagemService.registrarCheckpoint`) já chama `MensagemService.notificarAutomatica(entregaId, tipoEvento)` para `A_CAMINHO`/`CHEGADA` — interface definida em `../HU20-registrar-marcos-progresso-entrega/data-model.md`; esta HU fornece a implementação real, substituindo o `NoOpMensagemService` (`../HU20-registrar-marcos-progresso-entrega/tasks.md` T003/T011).
- **HU06** (`ComprovanteService.registrarComprovante`) chama `MensagemService.notificarAutomatica(entregaId, COMPROVANTE_REGISTRADO)`.
- **HU07** (`OcorrenciaService.registrarOcorrencia`) chama `MensagemService.notificarAutomatica(entregaId, OCORRENCIA_REGISTRADA)`.
