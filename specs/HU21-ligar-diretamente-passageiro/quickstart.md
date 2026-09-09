# Quickstart de Validação: HU21 — Ligar diretamente para o passageiro

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/ligacao.md](./contracts/ligacao.md) | **Modelo de dados**: [data-model.md](./data-model.md)

## Pré-requisitos

- Uma entrega de teste cujo BDO tem telefone do passageiro capturado (RD02).
- Uma segunda entrega de teste cujo BDO não tem telefone capturado.

## Passos

1. Abrir a tela da primeira entrega (com telefone) no app do motorista.
2. Confirmar visualmente que a opção de ligação direta está visível.
3. Tocar na opção e confirmar que o dispositivo inicia a discagem para o número correto (mesmo valor de `telefone` retornado por `GET /api/v1/entregas/{entregaId}/detalhe`).
4. Abrir a tela da segunda entrega (sem telefone) e confirmar que a opção de ligação **não** aparece.

## Resultado esperado

- Passo 2–3: opção visível e funcional, sem exigir digitação manual do número (SC-001, FR-001, FR-003).
- Passo 4: opção ausente quando não há telefone capturado (SC-002, FR-002).
