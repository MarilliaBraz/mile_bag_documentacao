# API Contract: HU17 — Conferir e corrigir meu relatório quinzenal

**Feature**: [../spec.md](../spec.md) | **Data model**: [../data-model.md](../data-model.md)

**Regenerado em 2026-09-09** — `viagemId` nas rotas abaixo passa a referenciar o `id` do `Trajeto` (HU04, renomeado de `Viagem`); a rota mantém o segmento `/viagens/` por ser a linguagem já usada de cara para o motorista ("minhas viagens").

Todos os endpoints abaixo são restritos ao motorista autenticado; o `motoristaId` é sempre resolvido a partir do claim do token, nunca recebido como parâmetro do cliente — mesmo padrão já usado em `/api/v1/plano` (HU16) e nos demais contratos tenant-scoped.

## `GET /api/v1/motorista/relatorio-quinzenal?periodoInicio={data}&periodoFim={data}`

Relatório sob demanda (não persistido) das entregas do motorista autenticado no período informado, com os valores atualmente vigentes (ajustados ou originais).

- **Response 200**: `{ periodoInicio, periodoFim, entregas: [{ entregaId, viagemId, bdoNumero, kmIda, kmVolta, tarifaAplicada, valorPedagio, temAjuste: boolean }] }` — `viagemId` é o id do Trajeto, usado nas rotas de ajuste abaixo (evita uma chamada extra por linha). `temAjuste = true` quando ao menos um campo daquele trajeto tem `AjusteViagem` registrado.
- **Response 400**: `periodoInicio`/`periodoFim` ausentes ou `periodoInicio > periodoFim`.

## `GET /api/v1/motorista/viagens/{viagemId}/ajustes`

Histórico completo de ajustes de um trajeto, mais recente primeiro.

- **Response 200**: lista de `AjusteViagem` (`campo`, `valorAnterior`, `valorNovo`, `justificativa`, `criadoEm`).
- **Response 403**: o trajeto não pertence a uma entrega do motorista autenticado (FR-007).
- **Response 404**: `viagemId` inexistente.

## `POST /api/v1/motorista/viagens/{viagemId}/ajustes`

Registra um novo ajuste. Nunca atualiza ou apaga um ajuste existente, nem os campos finais consolidados do trajeto — sempre cria um novo registro (RD13).

- **Request**: `{ campo: "KM_IDA" | "KM_VOLTA" | "TARIFA_APLICADA" | "VALOR_PEDAGIO", valorNovo: string, justificativa: string }`
- **Response 201**: ajuste criado; corpo com o `AjusteViagem` completo, incluindo `valorAnterior` resolvido pelo servidor no momento da criação (FR-009).
- **Response 400**: `justificativa` vazia ou ausente (FR-004, Acceptance Scenario 2); `campo` fora do enum; `valorNovo` ausente.
- **Response 403**: o trajeto não pertence a uma entrega do motorista autenticado (FR-007, Edge Case 1).
- **Response 404**: `viagemId` inexistente, ou a entrega ainda não tem trajeto consolidado (FR-008, Edge Case 2).
