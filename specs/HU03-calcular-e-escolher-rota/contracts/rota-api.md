# Contrato de API: Rota (HU03)

**Feature**: [../spec.md](../spec.md)

**Regenerado em 2026-09-09** — os dois endpoints abaixo passam a ser chamáveis a qualquer momento durante a execução da viagem, não só antes de HU04 iniciar a viagem. A navegação exibida ao motorista usa sempre estes cálculos internos — não há endpoint ou handoff para app de mapas externo.

## `POST /api/v1/entregas/{entregaId}/rotas/calcular`

Calcula as alternativas de rota entre a posição atual do motorista (ou a base, se a viagem ainda não começou) e o endereço de entrega do BDO associado. Pode ser chamado quantas vezes forem necessárias, inclusive com a viagem já em execução (recálculo por desvio).

- **Request**: opcionalmente, coordenadas de destino ajustadas manualmente (quando a geocodificação automática falhou).
- **Response 200**: lista de alternativas de rota (distância, tempo estimado, trechos com pedágio) e `motorRotasDisponivel`. Lista vazia com `motorRotasDisponivel = true` significa que o motor de rotas respondeu mas não achou caminho; com `motorRotasDisponivel = false`, que o motor está fora do ar (falha de conexão ou erro 5xx). Nos dois casos a resposta continua 200, e o motorista pode traçar rota própria.
  - `tracados`: para cada alternativa, `alternativaId` e `pontos` (lista de coordenadas), só para desenhar no mapa. Vem simplificado (desvio máximo de 5 m do traçado do motor de rotas) e não é gravado.
- **Erros**:
  - `404` — entrega não encontrada, não pertence ao tenant, ou ainda não autoatribuída.
  - `422` — endereço não pôde ser geocodificado e nenhuma coordenada manual foi informada.

## `POST /api/v1/entregas/{entregaId}/rotas/selecionar`

Registra a rota escolhida pelo motorista (sugerida ou própria). Se a viagem ainda não foi iniciada, fica como a seleção corrente, consumida por `POST /api/v1/entregas/{entregaId}/viagem/iniciar` (contrato de HU04) como o `CalculoRota` inicial. Se a viagem já está em execução, este mesmo endpoint aciona `ViagemService.registrarCalculoRota` (HU04) e a seleção vira um novo `CalculoRota` no histórico do trajeto, sem apagar os anteriores.

- **Request**: `tipoSelecao` (`sugerida` ou `propria`), identificador da alternativa (quando sugerida) ou traçado manual + `justificativa` (quando própria).
- **Response 200**: seleção registrada — como cálculo inicial (viagem ainda não iniciada) ou como novo `CalculoRota` do trajeto em execução (HU04).
- **Erros**:
  - `400` — `tipoSelecao = propria` sem `justificativa`.
  - `404` — entrega não encontrada ou não pertence ao tenant.
  - `409` — a viagem desta entrega já está encerrada (trajeto consolidado, HU04); não é possível registrar novo cálculo.
