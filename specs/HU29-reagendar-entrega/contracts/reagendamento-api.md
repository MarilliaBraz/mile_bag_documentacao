# Contrato de API: Reagendamento (HU29)

## `POST /api/v1/configuracoes/motivos-ocorrencia` (HU11, ampliado)
- **Request**: `{ descricao, reagendamento? }` — `reagendamento` ausente/nulo = `false`.
- **Response 201** e `GET .../motivos-ocorrencia`: acrescentam `reagendamento: boolean`.

## `POST /api/v1/entregas/{entregaId}/ocorrencias` (HU07, ampliado)
- **Request**: `{ motivoOcorrenciaId, descricaoAdicional?, idLocal?, janelaInicio?, janelaFim? }` — instantes ISO-8601.
- **400**: motivo de reagendamento sem janela; janela com motivo comum; só um dos dois campos; fim não posterior ao início.
- **Response** (201/200, inalterado) e `GET`: acrescentam `janelaInicio` e `janelaFim` (nulos fora de reagendamento).

## `POST /api/v1/sync/eventos` — `OCORRENCIA_REGISTRADA` (HU08, ampliado)
Payload aceita `janelaInicio` e `janelaFim`, com as mesmas regras.

## Painel (HU19, ampliado)
- `GET /api/v1/motorista/bdos-disponiveis`: passa a incluir entregas `REABERTA` sem motorista; cada item acrescenta `reaberta: boolean` e `janelaReagendamento: { inicio, fim } | null`.
- `GET /api/v1/motorista/painel-entregas` (itens) e `GET /api/v1/entregas/{id}/detalhe`: acrescentam `janelaReagendamento`.

## Mensagem automática (HU18)
Novo `tipoEvento` `REAGENDAMENTO_REGISTRADO`, com a janela no texto.
