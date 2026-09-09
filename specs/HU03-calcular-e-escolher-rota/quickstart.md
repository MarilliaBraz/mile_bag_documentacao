# Quickstart de Validação: HU03 — Calcular e recalcular a rota da entrega

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/rota-api.md](./contracts/rota-api.md) | **Modelo de dados**: [data-model.md](./data-model.md)

**Regenerado em 2026-09-09** — acrescenta o teste de recálculo com a viagem já em execução (passos 7–8).

## Pré-requisitos

- HU02 validada: uma entrega autoatribuída ao motorista de teste.
- Serviço de rotas (Valhalla/OSRM) e geocodificação (Nominatim/Photon) disponíveis no ambiente (ver `../001-milebag-user-stories/plan.md`).
- Um endereço de entrega válido e um endereço propositalmente não geocodificável, para cobrir o Edge Case correspondente.
- HU04 disponível no ambiente, para iniciar a viagem antes dos passos 7–8.

## Passos

1. Solicitar o cálculo de rota para a entrega de teste (`POST /api/v1/entregas/{entregaId}/rotas/calcular`).
2. Verificar que ao menos uma alternativa retorna com distância, tempo e pedágios.
3. Selecionar uma das alternativas sugeridas (`POST /api/v1/entregas/{entregaId}/rotas/selecionar`, `tipoSelecao = sugerida`).
4. Repetir o cálculo para uma entrega com endereço não geocodificável; ajustar manualmente o ponto de destino e recalcular.
5. Selecionar rota própria sem informar justificativa e confirmar que o sistema rejeita a seleção.
6. Repetir a seleção de rota própria informando a justificativa.
7. Iniciar a viagem para a entrega de teste (`POST /api/v1/entregas/{entregaId}/viagem/iniciar`, contrato de HU04) e, em seguida, recalcular a rota (`POST /api/v1/entregas/{entregaId}/rotas/calcular` + `.../selecionar`) simulando um desvio.
8. Consultar o trajeto da viagem (`GET /api/v1/entregas/{entregaId}/viagem`, contrato de HU04) e confirmar que o cálculo inicial (passo 3) e o recálculo (passo 7) aparecem juntos no histórico.

## Resultado esperado

- Passo 2: ao menos uma alternativa de rota é retornada.
- Passo 3: seleção registrada com sucesso, pronta para virar o `CalculoRota` inicial em HU04.
- Passo 4: o recálculo funciona após o ajuste manual do destino.
- Passo 5: retorna 400 (justificativa ausente).
- Passo 6: seleção de rota própria registrada com sucesso.
- Passo 7: o recálculo funciona normalmente mesmo com a viagem já em execução, sem exigir nenhuma aprovação (SC-003 do spec desta HU).
- Passo 8: o histórico do trajeto contém ambos os cálculos (inicial e recálculo), nenhum foi descartado.
