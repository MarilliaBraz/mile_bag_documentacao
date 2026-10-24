# Quickstart de Validação: HU20 — Registrar marcos de progresso da entrega em campo

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/marcos-api.md](./contracts/marcos-api.md) | **Modelo de dados**: [data-model.md](./data-model.md)

## Pré-requisitos

- Uma entrega com viagem em execução (`POST /api/v1/entregas/{entregaId}/viagem/iniciar`, contrato de HU04).

## Passos

1. Chamar `POST /api/v1/entregas/{entregaId}/viagem/checkpoints` com `tipo: "a_caminho"` e confirmar `201`.
2. Consultar o trajeto (`GET /api/v1/entregas/{entregaId}/viagem`, contrato de HU04) e confirmar que o novo `CheckpointGps` aparece na lista.
3. Repetir o passo 1 com `tipo: "chegada"` e confirmar `201`, sem exigir que "a_caminho" tenha sido registrado antes (Edge Case).
4. Chamar `POST /api/v1/entregas/{entregaId}/viagem/checkpoints` com `tipo: "a_caminho"` uma segunda vez e confirmar que um novo registro é criado e que **nenhuma** nova notificação foi enviada ao passageiro (Edge Case, revisado em 2026-10-24).
5. Sem registrar nenhum marco numa segunda entrega de teste, chamar diretamente o encerramento com comprovante (HU06) e confirmar que funciona normalmente (Acceptance Scenario 4).
6. Consultar `GET /api/v1/motorista/painel-entregas` (contrato de HU19) e confirmar que `marcoMaisRecente` da primeira entrega reflete o último marco registrado (`chegada`, do passo 3/4).

## Resultado esperado

- Passos 1–4: marcos registrados livremente, em qualquer ordem e quantidade, sem bloqueio (SC-001, FR-004).
- Passo 5: encerramento sem marcos funciona normalmente (SC-002, FR-003).
- Passo 6: painel reflete o marco mais recente (FR-006).
- **Nota**: a notificação automática ao passageiro (FR-005) só é testável de ponta a ponta depois que HU18 (`MensagemService`) estiver implementada — até lá, os passos acima validam o registro do marco e sua visibilidade, mas não o envio da notificação.
