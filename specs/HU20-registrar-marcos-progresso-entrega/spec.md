# Feature Specification: HU20 — Registrar marcos de progresso da entrega em campo

**Feature Branch**: `HU20-registrar-marcos-progresso-entrega`

**Created**: 2026-09-09

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU20-registrar-marcos-progresso-entrega.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF19), `../../requisitos/04-regras-dominio.md` (RD05), `../../requisitos/05-regras-interface.md` (RI14). Spec guarda-chuva: `../001-milebag-user-stories/spec.md` (fora da consolidação — ver `../../README.md`). Depende de HU04 (`../HU04-iniciar-viagem-rota-congelada/`), que já modela o `CheckpointGps` e o endpoint `POST /api/v1/entregas/{entregaId}/viagem/checkpoints` reaproveitados aqui. Integra-se com HU18 (mensageria, `../HU18-trocar-mensagens-passageiro/spec.md`, com ciclo spec-kit gerado em 2026-09-09, depois desta HU) para a notificação automática ao passageiro (ver Assumptions).

**Nota de origem**: definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`../../evidencias/analise-fluxograma-ativmob.md` §3.4), que mostra os passos "Estou a caminho" e "Chegada no cliente" antes do desfecho final da entrega.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Sinalizar que estou a caminho ou que cheguei ao endereço (Priority: P1)

Como motorista, eu quero registrar que estou a caminho do endereço e que cheguei ao local, para que o passageiro seja avisado automaticamente do andamento da entrega, sem que eu precise fazer isso por outro canal.

**Why this priority**: Única User Story desta HU. Ataca diretamente o tipo de reclamação de horário de entrega não avisado identificado em `../../evidencias/reclame-aqui-pack-and-go.md`, e é um recurso que o app concorrente (ATIVMOB) já oferece hoje.

**Independent Test**: Com uma viagem em execução (HU04), registrar o marco "a caminho" e depois "chegada", e confirmar que ambos ficam visíveis no histórico do trajeto (HU04) e no painel (HU19), sem impedir o registro do comprovante (HU06) a qualquer momento.

**Acceptance Scenarios**:

1. **Given** que minha viagem está em execução, **When** toco em "Estou a caminho", **Then** o sistema registra o marco com um toque, sem exigir campos adicionais.
2. **Given** que já registrei "Estou a caminho", **When** chego ao endereço e toco em "Cheguei", **Then** o sistema registra o segundo marco, também com um toque.
3. **Given** que registrei um ou ambos os marcos, **When** o passageiro tem contato disponível na entrega (RD02), **Then** ele recebe uma notificação automática correspondente, pela mesma conversa da entrega (HU18).
4. **Given** que ainda não registrei nenhum marco, **When** registro o comprovante de entrega (HU06) diretamente, **Then** o sistema permite normalmente — os marcos são opcionais, nunca uma pré-condição.
5. **Given** que registrei os marcos de uma entrega, **When** consulto o painel de entregas do dia (HU19), **Then** vejo o marco mais recente daquela entrega.

### Edge Cases

- O que acontece se eu tocar em "Cheguei" sem ter tocado antes em "Estou a caminho"? O sistema permite normalmente — a ordem sugerida na interface (RI14) é uma recomendação visual, não uma trava (nenhum FR desta HU exige sequência obrigatória).
- O que acontece se eu tocar duas vezes no mesmo marco (ex.: "Estou a caminho" duas vezes)? Depois do primeiro registro, o botão do marco mostra o horário e fica desabilitado. Se um segundo registro chegar à API (ex.: toque duplo), ele é gravado sem erro, mas o passageiro não é avisado de novo; o painel (HU19) sempre mostra o mais recente.
- O que acontece se o passageiro não tiver telefone nem e-mail cadastrado no BDO? O marco é registrado normalmente; nenhuma notificação é enviada (RD14 — mensageria sem contato disponível simplesmente não dispara).
- O que acontece se eu estiver offline (HU08)? O marco é registrado localmente e sincronizado quando a conexão voltar; a notificação ao passageiro só é enviada depois da sincronização (não há como notificar sem conectividade).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: *Revisado em 2026-11-22.* Iniciar a viagem (HU04) vale como o marco "a caminho do endereço": o passageiro recebe um aviso só (o de viagem iniciada, com o link de acompanhamento) e o app não tem mais um botão "Estou a caminho" separado. Antes, o motorista registrava esse marco com um toque à parte, e o passageiro recebia dois avisos.
- **FR-002**: O sistema MUST permitir que o motorista registre o marco "chegada no endereço" durante a execução de uma viagem, com uma única ação (RI14). *Desde 2026-11-22, o botão "Cheguei ao endereço" leva direto ao registro da entrega (HU06), o próximo passo; o registro da entrega continua disponível sem a chegada (FR-003).*
- **FR-003**: O sistema MUST NOT exigir nenhum dos dois marcos como pré-condição para o registro do comprovante de entrega (HU06) ou de uma ocorrência (HU07) — o motorista pode encerrar a entrega a qualquer momento, com ou sem marcos registrados.
- **FR-004**: O sistema MUST NOT impor ordem obrigatória entre os dois marcos — cada um pode ser registrado independentemente, quantas vezes o motorista tocar.
- **FR-005**: O sistema MUST disparar uma notificação automática ao passageiro, pela conversa da entrega (HU18/RF17), no primeiro registro de cada marco da viagem, quando houver contato disponível (RD02) — sem impedir o registro do marco quando não houver.
- **FR-006**: O sistema MUST refletir o marco mais recente de cada entrega no painel de entregas do dia (HU19).
- **FR-007**: O sistema MUST funcionar em modo offline (HU08), registrando o marco localmente e sincronizando (incluindo a notificação) quando a conectividade for restabelecida.

### Key Entities

Esta HU não introduz nenhuma entidade nova — reaproveita `CheckpointGps`, já modelada em HU04 (`../HU04-iniciar-viagem-rota-congelada/data-model.md`), com `tipo = a_caminho` ou `tipo = chegada`. O disparo de notificação produz um registro de `Mensagem` (RD14), entidade de HU18.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O motorista consegue registrar qualquer um dos dois marcos com um único toque, sem telas intermediárias.
- **SC-002**: Registrar um marco nunca impede nem atrasa o registro do comprovante ou da ocorrência — verificável testando o encerramento direto, sem marcos, em 100% dos casos.
- **SC-003**: Toda entrega com contato de passageiro disponível recebe uma notificação a cada marco registrado.

## Assumptions

- **Dependência em aberto com HU18**: o disparo da notificação (FR-005) depende da implementação do serviço de mensageria de HU18 (`MensagemService`, `../HU18-trocar-mensagens-passageiro/`, com ciclo spec-kit já gerado). Esta HU define a interface esperada (`MensagemService.notificarAutomatica(entregaId, tipoEvento)`) e pode ser implementada e validada de ponta a ponta (registro dos marcos, reflexo no painel) independentemente da ordem de implementação — a notificação em si só funciona depois que HU18 for implementada (ver `tasks.md`).
- A API não limita quantas vezes um marco pode ser registrado na mesma entrega (Edge Case): cada registro é gravado, mas só o primeiro de cada marco gera aviso ao passageiro.
- A ordem sugerida na interface ("a caminho" antes de "chegada") é apenas uma recomendação de UX (RI14), não uma regra de negócio.
