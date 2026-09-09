# Quickstart de Validação: HU04 — Iniciar a viagem e registrar o trajeto real

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/viagem-api.md](./contracts/viagem-api.md) | **Modelo de dados**: [data-model.md](./data-model.md)

**Regenerado em 2026-09-09** — o passo a passo abaixo substitui o antigo teste de imutabilidade de snapshot por um teste de recálculo livre + consolidação com divergência.

## Pré-requisitos

- HU03 validada: uma entrega com rota selecionada (sugerida ou própria), com capacidade de recalcular a rota (não só selecionar uma vez).
- Acesso para simular, no ambiente de teste, checkpoints de GPS (partida, marcos de HU19/HU20 quando disponíveis, comprovante/ocorrência).

## Passos

1. Iniciar a viagem para a entrega de teste (`POST /api/v1/entregas/{entregaId}/viagem/iniciar`), com coordenadas de partida.
2. Consultar o trajeto (`GET /api/v1/entregas/{entregaId}/viagem`) e confirmar que existe um `CalculoRota` com `ehRotaInicial = true` e um `CheckpointGps` do tipo `partida`.
3. Recalcular a rota ao menos duas vezes durante a execução (`POST /api/v1/entregas/{entregaId}/rotas/selecionar`, contrato de HU03), simulando desvios com quilometragem maior que a original.
4. Consultar novamente o trajeto e confirmar que **todos** os `CalculoRota` anteriores continuam presentes no histórico (nenhum foi apagado ou sobrescrito).
5. Registrar um `CheckpointGps` do tipo `comprovante` (simulando o encerramento via HU06) e chamar `POST /api/v1/entregas/{entregaId}/viagem/encerrar` **sem** `justificativaDivergencia`, com a quilometragem final divergindo ≥ 20% (ou ≥ 3 km) da rota inicial.
6. Repetir a chamada de encerramento agora **com** `justificativaDivergencia` preenchida.
7. Tentar iniciar uma segunda viagem para a mesma entrega.
8. Tentar iniciar uma viagem para uma entrega sem rota selecionada.
9. Reenviar a chamada de encerramento do passo 6 uma segunda vez (idempotência).

## Resultado esperado

- Passo 1: retorna 201 com o trajeto criado (`status = em_execucao`).
- Passo 4: a lista de `calculosRota` tem 3 itens (1 inicial + 2 recálculos), todos preservados, nenhum bloqueio ocorreu ao recalcular (SC-002 do spec desta HU).
- Passo 5: retorna 422 — divergência atingiu o limiar e nenhuma justificativa foi enviada; a entrega **não** foi impedida de continuar (o erro é da chamada de encerramento, não um bloqueio de fluxo — a UI deve pedir a justificativa e reenviar).
- Passo 6: retorna 200, `status = encerrado`, `justificativaDivergencia` preenchida, valores finais consolidados (SC-004).
- Passo 7: retorna 409.
- Passo 8: retorna 422.
- Passo 9: retorna 200 com o mesmo resultado do passo 6, sem duplicar nem alterar a consolidação (idempotência, ver `research.md`).
