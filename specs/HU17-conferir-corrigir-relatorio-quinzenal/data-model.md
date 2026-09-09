# Fase 1 — Modelo de Dados: HU17

**Feature**: [spec.md](./spec.md)

**Regenerado em 2026-09-09** — `viagemId` passa a referenciar `Trajeto` (HU04, renomeado de `Viagem`); o "valor congelado original" vira o "valor final consolidado do trajeto". A mecânica de `AjusteViagem` (registro aditivo, nunca sobrescrito) não muda. Ver `../HU04-iniciar-viagem-rota-congelada/data-model.md` e `../../evidencias/analise-fluxograma-ativmob.md` §3.2.

## Entidade: AjusteViagem

Representa RD13 (`../../requisitos/04-regras-dominio.md`). Registro aditivo — nunca atualizado nem apagado após a criação.

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `id` | identificador | sim | — |
| `trajetoId` | referência a Trajeto | sim | Deve existir e pertencer a uma Entrega do `motoristaId` autor (FR-007, FR-008) |
| `campo` | enum: `KM_IDA`, `KM_VOLTA`, `TARIFA_APLICADA`, `VALOR_PEDAGIO` | sim | Define qual valor calculado está sendo corrigido (FR-003) |
| `valorAnterior` | texto | sim | Valor vigente no momento do ajuste (o final consolidado do trajeto — `kmIdaFinal`/`kmVoltaFinal`/`pracasPedagioFinal` —, ou o ajuste anterior mais recente do mesmo campo, se houver) — mantido para exibição, não recalculado depois |
| `valorNovo` | texto | sim | Valor informado pelo motorista |
| `justificativa` | texto | sim | Não pode ser vazia (FR-004); nenhum ajuste é persistido sem esse campo |
| `motoristaId` | referência a Usuário (perfil motorista) | sim | Deve ser o mesmo motorista da Entrega associada ao Trajeto (FR-007) |
| `criadoEm` | data/hora | sim | — |

**Regras de validação**:
- `justificativa` vazia ou ausente MUST rejeitar a criação do ajuste (FR-004).
- `motoristaId` diferente do motorista da Entrega associada MUST rejeitar a criação (FR-007).
- A única exigência sobre a Entrega é que seu Trajeto já tenha sido consolidado (encerrado, HU04) — o ajuste não depende do status da Entrega ser `ENCERRADA_COM_SUCESSO` (FR-008). Distinto da justificativa de divergência de RN14 (HU04): aquela é exigida no próprio momento do encerramento, dentro do fluxo do motorista em campo; o `AjusteViagem` desta HU é uma correção posterior, feita na conferência do relatório quinzenal.
- Nenhuma operação de UPDATE ou DELETE é exposta para `AjusteViagem` — toda correção, inclusive uma reversão, é um novo registro (research.md, item 2).

**Resolução do valor vigente de um campo**: o valor vigente de `(trajetoId, campo)` é o `valorNovo` do `AjusteViagem` mais recente (maior `criadoEm`) para esse par; se não existir nenhum, é o valor final correspondente do `Trajeto` consolidado (`kmIdaFinal`, `kmVoltaFinal`, tarifa resolvida, valor de pedágio — ver [HU04](../HU04-iniciar-viagem-rota-congelada/data-model.md)).

**Relacionamentos**:
- `AjusteViagem` N:1 `Trajeto` ([HU04](../HU04-iniciar-viagem-rota-congelada/data-model.md)) — nunca modifica o registro de `Trajeto`.
- `AjusteViagem` N:1 `Usuário` (motorista autor).
- `AjusteViagem` é consumido por [HU12](../HU12-gerar-fechamento-quinzenal/data-model.md) na montagem de `ItemFechamento` — ver nota de dependência cruzada abaixo.

**Não modificado nesta HU**: `Trajeto` (HU04), `Entrega` (spec-mãe), `TabelaTarifa` (HU09), `PracaPedagio`/`PracaPedagioValor` (HU10) — todos apenas consultados.

**Dependência cruzada com HU12**: ao montar `ItemFechamento.valorPagamentoEntrega` e `ItemFechamento.valorReembolsoPedagio`, o serviço de fechamento MUST considerar o `AjusteViagem` mais recente de cada campo do `Trajeto` da entrega (se existir), em vez de usar sempre o valor final bruto consolidado. Ver `../HU12-gerar-fechamento-quinzenal/data-model.md` (nota recíproca) e `research.md` (item 4) desta HU.
