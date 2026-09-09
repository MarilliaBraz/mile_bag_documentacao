# Quickstart de Validação: HU02 — Autoatribuir a entrega

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/entrega-api.md](./contracts/entrega-api.md) | **Modelo de dados**: [data-model.md](./data-model.md)

## Pré-requisitos

- HU01 validada: um BDO confirmado disponível (`origem = FOTO_MANUAL`, `statusConferencia = confirmado`), sem entrega atribuída.
- Dois usuários motoristas de teste, do mesmo tenant, para validar o cenário de dupla atribuição.
- Caixa de entrada de e-mail do tenant de teste provisionada, e um e-mail de teste no formato de telex WorldTracer disponível para envio (para validar o recebimento automático).

## Passos

1. Autenticar como Motorista A.
2. Autoatribuir a entrega do BDO confirmado por fotografia (`POST /api/v1/entregas/{bdoId}/autoatribuir`).
3. Consultar a lista de entregas do Motorista A (`GET /api/v1/entregas?motorista=me`) e confirmar que a entrega aparece com `status = ATRIBUIDA` (o filtro `status=EM_ANDAMENTO` só passa a retornar resultados depois que HU04 estiver implementada).
4. Autenticar como Motorista B e tentar autoatribuir a mesma entrega.
5. Enviar o e-mail de teste (telex WorldTracer válido) para a caixa de entrada do tenant e aguardar o `BdoEmailListener` processá-lo.
6. Verificar que um BDO novo foi criado automaticamente, com `origem = EMAIL_AUTOMATICO` e `statusConferencia = confirmado`, sem passar por nenhuma tela de conferência.
7. Autoatribuir esse BDO ao Motorista A (`POST /api/v1/entregas/{bdoId}/autoatribuir`) e confirmar que funciona do mesmo modo que o passo 2.
8. Enviar um segundo e-mail de teste, propositalmente fora do formato esperado, e verificar que nenhum BDO é criado a partir dele.

## Resultado esperado

- Passo 2: retorna 201, com `motoristaResponsavel` = Motorista A.
- Passo 3: a entrega aparece na lista do Motorista A.
- Passo 4: retorna 409 — a entrega já está atribuída ao Motorista A; a lista do Motorista B não deve incluí-la.
- Passo 6: o BDO criado automaticamente nunca passa por `statusConferencia = pendente` — nasce direto `confirmado`.
- Passo 7: a autoatribuição de um BDO por e-mail funciona de forma idêntica à de um BDO por fotografia (mesmo endpoint, mesma resposta).
- Passo 8: nenhum BDO novo aparece na lista de BDOs disponíveis (HU19) a partir do e-mail malformado.
