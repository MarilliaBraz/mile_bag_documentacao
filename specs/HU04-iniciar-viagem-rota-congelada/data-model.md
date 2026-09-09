# Fase 1 — Modelo de Dados: HU04

**Feature**: [spec.md](./spec.md)

**Regenerado em 2026-09-09** — substitui a entidade "Viagem (snapshot de rota)", imutável desde a criação, pela entidade **Trajeto**, composta por uma sequência de `CalculoRota` e `CheckpointGps` consolidada apenas no encerramento. Ver `spec.md` (nota de origem) e `../../requisitos/04-regras-dominio.md` (RD04).

## Entidade: Trajeto

Registro criado no início da viagem, a partir da Proposta de Rota inicialmente selecionada (ver `../HU03-calcular-e-escolher-rota/data-model.md`). Ao contrário do modelo anterior, o Trajeto em si não trava nenhum valor até o encerramento — ele acumula `CalculoRota` e `CheckpointGps` ao longo da execução. Ver `../../requisitos/04-regras-dominio.md` (RD04) e `../../requisitos/03-regras-negocio.md` (RN02, RN14).

| Campo | Descrição | Regra |
|---|---|---|
| id | Identificador único do trajeto | — |
| entregaId | Entrega à qual o trajeto pertence | Obrigatório; 1:1 — uma entrega tem no máximo um trajeto iniciado (FR-005) |
| status | `em_execucao` \| `encerrado` | Transiciona para `encerrado` apenas junto com o encerramento da Entrega (POD ou ocorrência) |
| dataInicio | Data/hora do início da viagem | — |
| kmIdaFinal, kmVoltaFinal | Quilometragem final consolidada (ida/volta) | `null` até o encerramento; calculado a partir dos `CalculoRota` e `CheckpointGps` na consolidação (FR-007) |
| pracasPedagioFinal | Lista final de trechos com pedágio, consolidada | `null` até o encerramento; itens sem valor cadastrado são sinalizados (FR-010), não bloqueiam |
| tempoFinal | Tempo final consolidado | `null` até o encerramento |
| justificativaDivergencia | Texto livre do motorista | Obrigatório apenas se a divergência de RN14 for atingida (FR-008); `null` caso contrário |

**Validações**:
- Só pode existir um Trajeto por Entrega (FR-005): tentativa de criar um segundo MUST ser rejeitada.
- Todo Trajeto deve ter ao menos um `CalculoRota` (o inicial) associado a uma Proposta de Rota de HU03 — não existe Trajeto "do zero".
- `kmIdaFinal`/`kmVoltaFinal`/`pracasPedagioFinal`/`tempoFinal` só podem ser preenchidos uma vez, no momento da consolidação (encerramento da Entrega); depois disso, o Trajeto e seus `CalculoRota`/`CheckpointGps` associados tornam-se somente leitura (a correção pós-encerramento passa a ser feita via Ajuste — RD13/HU17, fora desta HU).
- `justificativaDivergencia` MUST estar preenchida antes de permitir a transição de `status` para `encerrado` sempre que `|kmIdaFinal + kmVoltaFinal − kmIdaInicial − kmVoltaInicial|` for ≥ 20% do valor inicial OU ≥ 3 km — o que for maior (limiar configurável por tenant, ver HU11).

**Efeito colateral na Entrega**: ao criar o Trajeto (iniciar a viagem), esta HU é responsável por transicionar `Entrega.status` para `EntregaStatus.EM_ANDAMENTO` — enum canônico definido em `../HU02-autoatribuir-entrega/data-model.md`. Essa transição faz parte da mesma operação transacional de criação do Trajeto (nunca uma etapa separada).

**Relacionamentos**: um Trajeto pertence a exatamente uma Entrega, tem muitos `CalculoRota` e muitos `CheckpointGps`, e é a base exclusiva para o cálculo do pagamento consumido no Fechamento (fora do escopo desta HU — ver spec guarda-chuva, User Story 2).

## Entidade: CalculoRota

Um registro datado dentro do Trajeto, gerado por HU03 toda vez que o motorista calcula ou recalcula a rota. Nenhum `CalculoRota` é editado ou apagado — cada recálculo cria um novo registro.

| Campo | Descrição | Regra |
|---|---|---|
| id | Identificador único do cálculo | — |
| trajetoId | Trajeto ao qual pertence | Obrigatório |
| kmIda, kmVolta | Quilometragem calculada (ida/volta) | Herdado da Proposta de Rota de HU03 |
| pracasPedagio | Trechos com pedágio identificados neste cálculo | Itens sem valor cadastrado são sinalizados, não bloqueiam |
| tempoEstimado | Tempo estimado deste cálculo | — |
| origemSelecao | `sugerida` \| `propria`, herdado da Proposta de Rota de HU03 | — |
| dataHora | Momento em que este cálculo foi usado pelo motorista | — |
| ehRotaInicial | `true` apenas para o primeiro `CalculoRota` do Trajeto | Exatamente um `CalculoRota` por Trajeto tem esse valor `true` — é a referência de divergência de RN14 |

**Validações**:
- Imutável após a criação (FR-004) — um recálculo sempre cria um novo `CalculoRota`, nunca altera um existente.
- `ehRotaInicial = true` em exatamente um registro por Trajeto, atribuído automaticamente ao primeiro `CalculoRota` criado.

## Entidade: CheckpointGps

Coordenadas e horário capturados num momento específico da execução da viagem.

| Campo | Descrição | Regra |
|---|---|---|
| id | Identificador único do checkpoint | — |
| trajetoId | Trajeto ao qual pertence | Obrigatório |
| tipo | `partida` \| `a_caminho` \| `chegada` \| `comprovante` \| `ocorrencia` | `a_caminho`/`chegada` vêm de HU19/HU20; `comprovante`/`ocorrencia` vêm de HU06/HU07 (RD06/RD07) |
| lat, lng | Coordenadas capturadas | `null` se `ausente = true` |
| dataHora | Momento da captura | — |
| ausente | `true` quando o GPS não pôde ser capturado nesse momento | Não bloqueia o fluxo (Edge Case de `spec.md`) |

**Validações**:
- Imutável após a criação.
- Um Trajeto sempre tem ao menos um `CheckpointGps` do tipo `partida` (mesmo que `ausente = true`).

## Fluxo de consolidação (no encerramento da Entrega)

1. A Entrega é encerrada (POD via HU06 ou ocorrência via HU07), o que cria o `CheckpointGps` final (`comprovante` ou `ocorrencia`).
2. O sistema soma os `CalculoRota` efetivamente usados ao longo da execução (o último cálculo ativo determina a rota final) e cruza com os `CheckpointGps` registrados para consolidar `kmIdaFinal`, `kmVoltaFinal`, `pracasPedagioFinal` e `tempoFinal` no Trajeto.
3. O sistema compara a soma de `kmIdaFinal + kmVoltaFinal` com a soma do `CalculoRota` com `ehRotaInicial = true`. Se a divergência atingir o limiar de RN14, a transição de `Trajeto.status` para `encerrado` fica condicionada ao preenchimento de `justificativaDivergencia`.
4. `Trajeto.status` passa a `encerrado`, junto com `Entrega.status`.
