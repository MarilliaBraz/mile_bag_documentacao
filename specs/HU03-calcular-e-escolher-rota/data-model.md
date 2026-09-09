# Fase 1 — Modelo de Dados: HU03

**Feature**: [spec.md](./spec.md)

**Regenerado em 2026-09-09** — a Proposta de Rota pode ser calculada e selecionada repetidamente durante toda a execução da viagem (não só antes de iniciar), navegando sempre dentro do próprio app. Ver `spec.md` (nota de origem).

## Entidade: Proposta de Rota (transitória)

Representa uma opção de trajeto calculada para uma entrega já autoatribuída (ver `../HU02-autoatribuir-entrega/data-model.md`). Não é persistida como registro definitivo — existe apenas até a seleção do motorista. Antes do início da viagem, a seleção só fica guardada como a "rota escolhida" corrente; depois do início (HU04), cada seleção vira um `CalculoRota` permanente no histórico do trajeto (`../HU04-iniciar-viagem-rota-congelada/data-model.md`).

| Campo | Descrição | Regra |
|---|---|---|
| entregaId | Entrega para a qual a rota foi calculada | Obrigatório |
| origem | Ponto de partida (base do motorista) | — |
| destino | Endereço de entrega (geocodificado a partir do BDO, ou ajustado manualmente) | Editável manualmente quando a geocodificação falha (FR-006) |
| alternativas | Lista de opções de trajeto, cada uma com distância, tempo estimado e trechos com pedágio | Ao menos uma opção quando o cálculo automático é possível |
| tipoSelecao | `sugerida` \| `propria` | Determina se `justificativa` é obrigatória |
| justificativa | Texto livre exigido quando `tipoSelecao = propria` | Obrigatório nesse caso (FR-005) |

**Validações**:
- `justificativa` MUST estar preenchida quando `tipoSelecao = propria`.
- A Proposta de Rota não gera nenhum efeito no cálculo de pagamento por si só — isso só ocorre quando ela é registrada como `CalculoRota` no Trajeto (HU04), ao iniciar a viagem ou a cada recálculo posterior.

**Relacionamentos**: uma Proposta de Rota referencia uma Entrega (HU02) e, quando selecionada, origina um `CalculoRota` do Trajeto (HU04) — o primeiro, ao iniciar a viagem, ou um adicional, a cada recálculo durante a execução.
