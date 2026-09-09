# Quickstart de Validação: HU19 — Visualizar o painel de entregas do dia

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/painel-api.md](./contracts/painel-api.md) | **Modelo de dados**: [data-model.md](./data-model.md)

## Pré-requisitos

- Um motorista autenticado com ao menos duas entregas autoatribuídas (HU02) em estados diferentes (ex.: uma `ATRIBUIDA`, outra `EM_ANDAMENTO` via HU04).
- Uma dessas entregas com uma bagagem carona vinculada (HU05).
- Dois BDOs confirmados sem motorista responsável: um com `origem = FOTO_MANUAL` (HU01) e outro com `origem = EMAIL_AUTOMATICO` (HU02, RF21).

## Passos

1. Chamar `GET /api/v1/motorista/painel-entregas` e confirmar que `contadorPendentes` é igual ao número de entregas de teste, e que a lista `entregas` traz todas elas.
2. Confirmar que a entrega com bagagem carona traz o item correspondente em `bagagensCarona`.
3. Chamar `GET /api/v1/entregas/{entregaId}/detalhe` para uma das entregas e confirmar que retorna passageiro, endereço, dados do BDO e bagagens vinculadas.
4. Registrar o comprovante de entrega (HU06) para uma das entregas e chamar novamente `GET /api/v1/motorista/painel-entregas`.
5. Registrar uma ocorrência (HU07) para outra e confirmar que ela continua aparecendo no painel com `status = REABERTA`.
6. Com um motorista sem nenhuma entrega pendente, chamar `GET /api/v1/motorista/painel-entregas`.
7. Chamar `GET /api/v1/motorista/bdos-disponiveis` e confirmar que os dois BDOs de teste aparecem, cada um com o `origem` correto.
8. Autoatribuir o BDO com `origem = EMAIL_AUTOMATICO` (`POST /api/v1/entregas/{bdoId}/autoatribuir`, HU02) e chamar novamente `GET /api/v1/motorista/bdos-disponiveis` e `GET /api/v1/motorista/painel-entregas`.
9. Com um tenant sem nenhum BDO disponível, chamar `GET /api/v1/motorista/bdos-disponiveis`.

## Resultado esperado

- Passo 1: contador e lista corretos (SC-002).
- Passo 4: a entrega encerrada não aparece mais na lista, e `contadorPendentes` diminui em 1 (SC-003, Acceptance Scenario 3).
- Passo 5: a entrega reaberta continua pendente (Edge Case "entrega reaberta").
- Passo 6: `200` com `contadorPendentes: 0` e `entregas: []`, sem erro (Acceptance Scenario 5).
- Passo 7: os dois BDOs aparecem, distinguíveis pelo campo `origem` (SC-004).
- Passo 8: o BDO autoatribuído some de `bdos-disponiveis` e a entrega correspondente passa a aparecer em `painel-entregas` (Acceptance Scenario 7).
- Passo 9: `200` com `bdos: []`, sem erro (Acceptance Scenario 8).
