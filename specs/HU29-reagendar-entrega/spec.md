# Feature Specification: HU29 — Reagendar a entrega com o passageiro

**Feature Branch**: `feature/oportunidades-campo-hu28-hu30`

**Created**: 2026-10-22

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart)

**Origem**: `evidencias/analise-oportunidades.md` §2.1 — diagnóstico Q31 (reagendamento, 100% dos votos, a funcionalidade de maior impacto) e Reclame Aqui #2/#4. HU em `../../HUs/motorista/HU29-reagendar-entrega.md`. Requisitos: RF22, RD07 (revisada), RN05 (esclarecida), RD15 (revisada), RI17.

## Decisão de desenho

Sem status novo em `EntregaStatus`: o reagendamento é uma **ocorrência** (RF07) cujo motivo é do tipo reagendamento. A entrega é reaberta como em qualquer ocorrência (RN05) e carrega a janela combinada. Assim, nenhum fluxo que já trata `REABERTA` (painel, autoatribuição, fechamento, sincronização) precisou mudar de comportamento.

## Defeito corrigido junto (pré-existente, HU07/HU19)

A entrega reaberta por ocorrência ficava **sem motorista** (`EntregaService.reabrirParaNovaTentativa`) e, ao mesmo tempo, **fora da lista de disponíveis** (`findConfirmadosSemEntrega` excluía todo BDO com entrega) — ou seja, invisível para todos os motoristas, sem caminho de volta pela interface. O `spec.md` de HU19 dizia que ela "continua aparecendo no painel", o que nunca aconteceu com o motorista nulo. A consulta passou a incluir entregas `REABERTA` sem motorista (`BdoRepository.findDisponiveisParaAutoatribuicao`), que voltam à lista marcadas como "Nova tentativa"; RN05 foi esclarecida.

## User Scenarios & Testing

### User Story 1 - Registrar a janela combinada (Priority: P1)

1. **Given** um motivo marcado como reagendamento pelo administrador (HU11), **When** o motorista o escolhe na ocorrência, **Then** aparecem data, "Das" e "Até", obrigatórios; o envio fica desabilitado até a janela estar completa.
2. **Given** fim antes do início ou faixa já passada, **Then** o app mostra o erro e não envia. A API só confere fim > início (registro offline pode sincronizar depois da janela).
3. **Given** um motivo comum, **Then** não há campos de janela; janela enviada com motivo comum → **400**; motivo de reagendamento sem janela → **400**.
4. **Given** o reagendamento registrado, **Then** a entrega volta para a lista de disponíveis com "Nova tentativa" e "Reagendada: sex., 23/10, 14:00 às 16:00"; quem a assumir continua vendo a janela no painel e no detalhe; o histórico de tentativas mostra a janela de cada reagendamento.
5. **Given** contato do passageiro, **Then** ele recebe "A nova tentativa de sua entrega (BDO X) foi reagendada para 23/10/2026, entre 14:00 e 16:00, como combinado." (fuso `milebag.fuso-horario`, padrão America/Sao_Paulo).
6. **Given** sem conexão, **Then** o registro vai para a fila (HU08) com a janela no payload.
7. **Given** uma nova ocorrência sem reagendamento, **Then** a janela anterior é descartada da entrega (continua no histórico da ocorrência).

## Requirements

- **FR-001**: V33 — `motivo_ocorrencia.reagendamento`, `ocorrencia.janela_inicio/fim` e `entrega.janela_reagendamento_inicio/fim` (com `CHECK` de as duas juntas e fim > início), novo `tipo_evento` `REAGENDAMENTO_REGISTRADO` em `mensagem`.
- **FR-002**: `JanelaReagendamento` (business/entrega/model) valida a janela; `OcorrenciaService` exige/proíbe conforme o motivo; `EntregaService.reabrirParaNovaTentativa(entregaId, janela)`.
- **FR-003**: lista de disponíveis inclui entregas reabertas; `ItemBdoDisponivelResponse` ganha `reaberta` e `janelaReagendamento`; `ItemPainelResponse`/`ItemPainelDetalheResponse` ganham `janelaReagendamento`.
- **FR-004**: contrato em `contracts/reagendamento-api.md`.

## Notas / limites conhecidos

- A janela não reordena nem prioriza nada (RN12): as listas seguem a ordem de chegada do BDO.
- O motivo de reagendamento é criado pelo administrador de cada tenant (o seed de V33 só vale para o tenant fixo de desenvolvimento de V13).
- O tipo do motivo não pode ser alterado depois de criado (desativar e criar outro), mesmo princípio de "nunca apagar" de HU11.
