# Quickstart: HU17 — Conferir e corrigir meu relatório quinzenal

**Feature**: [spec.md](./spec.md) | **Data model**: [data-model.md](./data-model.md) | **Contrato**: [contracts/relatorio-motorista-api.md](./contracts/relatorio-motorista-api.md)

**Regenerado em 2026-09-09** — `viagemId` passa a se referir ao `Trajeto` (HU04, renomeado de `Viagem`); "valor originalmente congelado" vira "valor final consolidado do trajeto".

## Pré-requisitos

- Um motorista autenticado com ao menos uma entrega já com trajeto de viagem consolidado (ver [`../HU04-iniciar-viagem-rota-congelada/quickstart.md`](../HU04-iniciar-viagem-rota-congelada/quickstart.md)) dentro do período de fechamento em andamento.

## Passos

1. Chamar `GET /api/v1/motorista/relatorio-quinzenal?periodoInicio=...&periodoFim=...` e confirmar que a entrega com trajeto consolidado aparece, com `temAjuste: false` e os valores finais consolidados do trajeto.
2. Chamar `POST /api/v1/motorista/viagens/{trajetoId}/ajustes` sem o campo `justificativa` e confirmar `400` (Acceptance Scenario 2).
3. Chamar novamente com `justificativa` preenchida, corrigindo `campo: "KM_IDA"`, e confirmar `201`, com `valorAnterior` igual ao valor final consolidado do trajeto.
4. Repetir o passo anterior chamando `GET /api/v1/motorista/relatorio-quinzenal` e confirmar que o valor de `kmIda` retornado agora é o ajustado e `temAjuste: true`.
5. Chamar `GET /api/v1/motorista/viagens/{trajetoId}/ajustes` e confirmar que o ajuste do passo 3 aparece no histórico (Acceptance Scenario 3).
6. Registrar um segundo ajuste no mesmo `campo` (`KM_IDA`) e confirmar, via `GET .../ajustes`, que os dois ajustes ficam preservados no histórico, não só o mais recente (Acceptance Scenario 5).
7. Como administrador do tenant, gerar o fechamento do período que contém essa entrega (ver [`../HU12-gerar-fechamento-quinzenal/quickstart.md`](../HU12-gerar-fechamento-quinzenal/quickstart.md)) e confirmar que o valor de pagamento da entrega reflete o `kmIda` ajustado, não o valor originalmente consolidado (Acceptance Scenario 4).
8. Tentar chamar `POST /api/v1/motorista/viagens/{trajetoId}/ajustes` para uma viagem de outro motorista e confirmar `403` (Edge Case 1).

## Resultado esperado

- Nenhum ajuste é aceito sem justificativa.
- O valor finalmente consolidado do trajeto nunca é sobrescrito — permanece consultável mesmo após um ou mais ajustes.
- O fechamento gerado depois de um ajuste usa o valor ajustado.
- Um motorista nunca consegue ajustar uma entrega que não é sua.
