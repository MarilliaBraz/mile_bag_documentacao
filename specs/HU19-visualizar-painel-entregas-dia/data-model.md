# Fase 1 — Modelo de Dados: HU19

**Feature**: [spec.md](./spec.md)

Esta HU não introduz nenhuma entidade persistida nova — é um read model agregado sobre entidades já existentes. Documentado aqui apenas o formato de saída da consulta.

## Read model: ItemPainel

Resultado agregado, montado por `PainelEntregasService` a partir de `Entrega` (`../HU02-autoatribuir-entrega/data-model.md`), `BDO` (`../HU01-capturar-bdo-por-fotografia/data-model.md`), `BagagemCarona` (`../HU05-vincular-bagagem-carona/data-model.md`) e `Trajeto` (`../HU04-iniciar-viagem-rota-congelada/data-model.md`). Não é uma tabela própria.

| Campo | Origem | Descrição |
|---|---|---|
| `entregaId` | `Entrega.id` | Identificador da entrega |
| `status` | `Entrega.status` | `ATRIBUIDA`, `EM_ANDAMENTO` ou `REABERTA` (nunca `AGUARDANDO_ATRIBUICAO` nem `ENCERRADA_COM_SUCESSO` — FR-001) |
| `bdoNumero`, `passageiroNome`, `endereco` | `BDO.camposExtraidos` | Dados resumidos exibidos na lista e no detalhe |
| `etiquetaBagagem` | `BDO.camposExtraidos` | Número de etiqueta de bagagem (RD02, nota de 2026-09-09) — exibido no detalhe |
| `bagagensCarona` | `BagagemCarona` (0..N) | Lista resumida das bagagens carona vinculadas a esta entrega (FR-003) |
| `dataAutoatribuicao` | `Entrega` (campo de auditoria já implícito na criação do registro em HU02) | Usado para ordenar a lista (mais antiga primeiro — FR-005, Assumptions) |
| `temTrajetoIniciado` | Existência de `Trajeto` (HU04) para esta entrega | `true` quando `status = EM_ANDAMENTO` |
| `marcoMaisRecente` | `CheckpointGps` de tipo `a_caminho`/`chegada` com maior `dataHora` no `Trajeto` desta entrega (HU20) | `null` até o primeiro marco ser registrado; campo derivado, não armazenado — ver `../HU20-registrar-marcos-progresso-entrega/data-model.md` |

## Resposta agregada: PainelEntregas

| Campo | Descrição |
|---|---|
| `contadorPendentes` | Quantidade de itens em `entregas` (FR-002) |
| `entregas` | Lista de `ItemPainel`, ordenada por `dataAutoatribuicao` ascendente |

## Read model: ItemBdoDisponivel

Resultado agregado, montado por `BdosDisponiveisService` a partir de `BDO` (`../HU01-capturar-bdo-por-fotografia/data-model.md`, campo `origem` incluído). Filtra BDOs com `statusConferencia = confirmado` e sem `Entrega` associada (FR-007).

| Campo | Origem | Descrição |
|---|---|---|
| `bdoId` | `BDO.id` | Identificador do BDO, usado em `POST /api/v1/entregas/{bdoId}/autoatribuir` (HU02) |
| `origem` | `BDO.origem` | `FOTO_MANUAL` \| `EMAIL_AUTOMATICO` — exibido na lista para o motorista distinguir a procedência |
| `bdoNumero`, `passageiroNome`, `endereco` | `BDO.camposExtraidos` | Dados resumidos exibidos na lista |
| `etiquetaBagagem` | `BDO.camposExtraidos` | Número de etiqueta de bagagem (RD02) |
| `dataCaptura` | `BDO.dataCaptura` | Data/hora da fotografia (`FOTO_MANUAL`) ou do recebimento do e-mail (`EMAIL_AUTOMATICO`); usado para ordenar a lista (mais antigo primeiro — FR-007) |

## Resposta agregada: BdosDisponiveis

| Campo | Descrição |
|---|---|
| `bdos` | Lista de `ItemBdoDisponivel`, ordenada por `dataCaptura` ascendente |

**Relacionamentos**: nenhum novo — apenas leitura das relações já definidas em HU01, HU02, HU04 e HU05.
