# Fase 1 — Modelo de Dados: HU18

**Feature**: [spec.md](./spec.md)

## Entidade: Mensagem

Representa RD14 (`../../requisitos/04-regras-dominio.md`). Registro aditivo — nunca atualizado nem apagado após a criação.

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `id` | identificador | sim | — |
| `entregaId` | referência a Entrega | sim | Uma mensagem nunca existe desvinculada de uma entrega (RD14) |
| `autor` | enum: `MOTORISTA`, `PASSAGEIRO`, `SISTEMA` | sim | `SISTEMA` para notificações automáticas (FR-005) |
| `canal` | enum: `WHATSAPP`, `EMAIL` | sim | Determinado pelo contato disponível na entrega no momento do envio (RD02, RD14); para mensagens recebidas, é o canal pelo qual chegaram |
| `tipo` | enum: `MANUAL`, `AUTOMATICA` | sim | `AUTOMATICA` só quando `autor = SISTEMA` |
| `conteudo` | texto | sim | Texto livre (manual) ou o texto do evento/template (automática) |
| `statusEnvio` | enum: `ENVIADA`, `FALHOU`, `RECEBIDA` | sim | `RECEBIDA` para mensagens vindas do passageiro; `ENVIADA`/`FALHOU` para as que o sistema tentou enviar (FR-009) |
| `criadoEm` | data/hora | sim | — |
| `tipoEvento` | enum, nulo se `tipo = MANUAL` | condicional | Um dos cinco eventos de FR-005 (`VIAGEM_INICIADA`, `A_CAMINHO`, `CHEGADA`, `COMPROVANTE_REGISTRADO`, `OCORRENCIA_REGISTRADA`) |

**Validações**:
- `entregaId` MUST sempre estar preenchido — nenhuma mensagem "solta".
- Nenhuma operação de UPDATE ou DELETE é exposta para `Mensagem` — é sempre um novo registro (mesmo princípio de HU17/`AjusteViagem` e de HU04/`CalculoRota`/`CheckpointGps`, todos append-only).
- `canal` só pode ser `WHATSAPP` se a entrega tiver telefone capturado (RD02), e só `EMAIL` se tiver e-mail — nunca um canal sem o contato correspondente.

**Relacionamentos**: `Mensagem` N:1 `Entrega`. Não referencia `Trajeto` (HU04) diretamente — o disparo automático (FR-005) é acionado pelos serviços de HU04/HU06/HU07/HU20 via `MensagemService.notificarAutomatica`, mas a `Mensagem` resultante só carrega o `entregaId`.

## Endereçamento por canal (não são campos persistidos, mas parte da regra de negócio)

- **WhatsApp**: identificado pelo número de telefone do BDO (RD02). Recebimento associa por telefone → entrega em aberto mais recente com esse contato (ver `research.md`, item 3).
- **E-mail**: cada entrega tem um endereço de resposta único, derivado do `entregaId` (ex.: `entrega-{entregaId}@mensagens.<domínio-da-plataforma>`), usado como `Reply-To` em todo envio — não é um campo armazenado em `Entrega`, é calculado a partir do `id` já existente.

## Efeito colateral em outras HUs (não modificado por esta HU, apenas consumido)

- **HU04** (`ViagemService.iniciarViagem`) chama `MensagemService.notificarAutomatica(entregaId, VIAGEM_INICIADA)`.
- **HU20** (`ViagemService.registrarCheckpoint`) já chama `MensagemService.notificarAutomatica(entregaId, tipoEvento)` para `A_CAMINHO`/`CHEGADA` — interface definida em `../HU20-registrar-marcos-progresso-entrega/data-model.md`; esta HU fornece a implementação real, substituindo o `NoOpMensagemService` (`../HU20-registrar-marcos-progresso-entrega/tasks.md` T003/T011).
- **HU06** (`ComprovanteService.registrarComprovante`) chama `MensagemService.notificarAutomatica(entregaId, COMPROVANTE_REGISTRADO)`.
- **HU07** (`OcorrenciaService.registrarOcorrencia`) chama `MensagemService.notificarAutomatica(entregaId, OCORRENCIA_REGISTRADA)`.
