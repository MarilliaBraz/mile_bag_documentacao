# Fase 1 — Modelo de Dados: HU17

**Feature**: [spec.md](./spec.md)

## Entidade: AjusteViagem

Representa RD13 (`../../requisitos/04-regras-dominio.md`). Registro aditivo — nunca atualizado nem apagado após a criação.

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `id` | identificador | sim | — |
| `viagemId` | referência a Viagem | sim | Deve existir e pertencer a uma Entrega do `motoristaId` autor (FR-007, FR-008) |
| `campo` | enum: `KM_IDA`, `KM_VOLTA`, `TARIFA_APLICADA`, `VALOR_PEDAGIO` | sim | Define qual valor calculado está sendo corrigido (FR-003) |
| `valorAnterior` | texto | sim | Snapshot do valor vigente no momento do ajuste (o congelado original, ou o ajuste anterior mais recente do mesmo campo, se houver) — mantido para exibição, não recalculado depois |
| `valorNovo` | texto | sim | Valor informado pelo motorista |
| `justificativa` | texto | sim | Não pode ser vazia (FR-004); nenhum ajuste é persistido sem esse campo |
| `motoristaId` | referência a Usuário (perfil motorista) | sim | Deve ser o mesmo motorista da Entrega associada à Viagem (FR-007) |
| `criadoEm` | data/hora | sim | — |

**Regras de validação**:
- `justificativa` vazia ou ausente MUST rejeitar a criação do ajuste (FR-004).
- `motoristaId` diferente do motorista da Entrega associada MUST rejeitar a criação (FR-007).
- A única exigência sobre a Entrega é que sua Viagem já exista (tenha sido congelada, HU04) — o ajuste não depende do status da Entrega ser `ENCERRADA_COM_SUCESSO` (FR-008).
- Nenhuma operação de UPDATE ou DELETE é exposta para `AjusteViagem` — toda correção, inclusive uma reversão, é um novo registro (research.md, item 2).

**Resolução do valor vigente de um campo**: o valor vigente de `(viagemId, campo)` é o `valorNovo` do `AjusteViagem` mais recente (maior `criadoEm`) para esse par; se não existir nenhum, é o valor correspondente no snapshot original da `Viagem` (`kmIda`, `kmVolta`, tarifa resolvida, valor de pedágio — ver [HU04](../HU04-iniciar-viagem-rota-congelada/data-model.md)).

**Relacionamentos**:
- `AjusteViagem` N:1 `Viagem` ([HU04](../HU04-iniciar-viagem-rota-congelada/data-model.md)) — nunca modifica o registro de `Viagem`.
- `AjusteViagem` N:1 `Usuário` (motorista autor).
- `AjusteViagem` é consumido por [HU12](../HU12-gerar-fechamento-quinzenal/data-model.md) na montagem de `ItemFechamento` — ver nota de dependência cruzada abaixo.

**Não modificado nesta HU**: `Viagem` (HU04), `Entrega` (spec-mãe), `TabelaTarifa` (HU09), `PracaPedagio`/`PracaPedagioValor` (HU10) — todos apenas consultados.

**Dependência cruzada com HU12**: ao montar `ItemFechamento.valorPagamentoEntrega` e `ItemFechamento.valorReembolsoPedagio`, o serviço de fechamento MUST considerar o `AjusteViagem` mais recente de cada campo da `Viagem` da entrega (se existir), em vez de usar sempre o valor bruto do snapshot original. Ver `../HU12-gerar-fechamento-quinzenal/data-model.md` (nota recíproca) e `research.md` (item 4) desta HU.
