# Contrato de API: Painel de Entregas (HU19)

**Feature**: [../spec.md](../spec.md)

## `GET /api/v1/motorista/painel-entregas`

Retorna a lista de entregas pendentes do motorista autenticado (`status` diferente de `ENCERRADA_COM_SUCESSO`), com o contador de pendentes. O `motoristaId` é sempre resolvido a partir do claim do token, nunca recebido como parâmetro do cliente — mesmo padrão já usado em `/api/v1/motorista/relatorio-quinzenal` (HU17).

- **Request**: sem parâmetros — sempre retorna todas as entregas pendentes do motorista autenticado (sem paginação, ver `research.md`).
- **Response 200**: `{ contadorPendentes: number, entregas: [{ entregaId, status, bdoNumero, passageiroNome, endereco, etiquetaBagagem, bagagensCarona: [{ id, etiquetaBagagem }], dataAutoatribuicao, temTrajetoIniciado, marcoMaisRecente: "a_caminho" | "chegada" | null }] }`, ordenado por `dataAutoatribuicao` ascendente. `marcoMaisRecente` reflete o checkpoint de progresso mais recente da entrega (HU20).
- **Erros**: nenhum esperado além de `401` (não autenticado) — a resposta é sempre `200`, inclusive com lista vazia (Acceptance Scenario 5 do spec).

## `GET /api/v1/entregas/{entregaId}/detalhe`

Retorna o detalhe completo de uma entrega específica, para a tela de detalhe aberta a partir do painel (FR-003).

- **Response 200**: dados completos do `ItemPainel` (ver `data-model.md`), incluindo todos os campos extraídos do BDO relevantes para o motorista em campo — entre eles `telefone` (usado por HU21 para a opção de ligação direta, e por HU18 para a mensageria) — não apenas o resumo do painel.
- **Erros**:
  - `403` — a entrega não pertence ao motorista autenticado.
  - `404` — entrega não encontrada, ou não pertence ao tenant.
