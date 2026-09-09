# Contrato de API: Trajeto da Viagem (HU04)

**Feature**: [../spec.md](../spec.md)

**Regenerado em 2026-09-09** — substitui o contrato do antigo "snapshot de viagem" imutável. Ver `../data-model.md`.

## `POST /api/v1/entregas/{entregaId}/viagem/iniciar`

Inicia o trajeto da viagem a partir da última rota selecionada (`POST /api/v1/entregas/{entregaId}/rotas/selecionar`, contrato de HU03). Cria o `Trajeto` (`status = em_execucao`), o `CalculoRota` inicial (`ehRotaInicial = true`) e um `CheckpointGps` do tipo `partida`.

- **Request**: `{ "lat"?: number, "lng"?: number }` — coordenadas do motorista no momento da partida; se omitidas, o `CheckpointGps` de partida é gravado com `ausente = true` (não bloqueia).
- **Response 201**: `Trajeto` criado (`id`, `status`, `dataInicio`, `calculoRotaInicial`, `checkpointPartida`).
- **Erros**:
  - `404` — entrega não encontrada ou não pertence ao tenant.
  - `422` — entrega não possui rota selecionada (HU03 não concluída).
  - `409` — entrega já possui um trajeto iniciado.

## `GET /api/v1/entregas/{entregaId}/viagem`

Consulta o trajeto da viagem, incluindo o histórico completo de `CalculoRota` e `CheckpointGps` registrados até o momento, e os campos finais consolidados quando já encerrado.

- **Response 200**: trajeto completo (`status`, `dataInicio`, lista de `calculosRota`, lista de `checkpoints`, e — se `status = encerrado` — `kmIdaFinal`, `kmVoltaFinal`, `pracasPedagioFinal`, `tempoFinal`, `justificativaDivergencia`).
- **Erros**:
  - `404` — entrega sem trajeto iniciado.

## `POST /api/v1/entregas/{entregaId}/viagem/checkpoints`

Registra um `CheckpointGps` avulso durante a execução. Usado pelos fluxos de HU19/HU20 ao marcar "a caminho"/"chegada", e internamente pelos fluxos de HU06/HU07 ao registrar o comprovante ou a ocorrência.

- **Request**: `{ "tipo": "a_caminho" | "chegada" | "comprovante" | "ocorrencia", "lat"?: number, "lng"?: number }` — `lat`/`lng` omitidos gravam o checkpoint com `ausente = true`.
- **Response 201**: `CheckpointGps` criado.
- **Erros**:
  - `404` — entrega sem trajeto em execução.
  - `409` — trajeto já encerrado (não aceita novos checkpoints).

## `POST /api/v1/entregas/{entregaId}/viagem/encerrar`

Consolida o trajeto — chamado internamente pelos fluxos de POD (HU06) ou ocorrência (HU07) ao concluir a entrega, não diretamente pelo motorista. Calcula `kmIdaFinal`, `kmVoltaFinal`, `pracasPedagioFinal` e `tempoFinal` a partir do histórico de `calculosRota` e `checkpoints`, e compara o total (ida + volta) com o `CalculoRota` de `ehRotaInicial = true` (RN14).

- **Request**: `{ "justificativaDivergencia"?: string }`.
- **Response 200**: trajeto consolidado (`status = encerrado`, valores finais).
- **Response 422**: divergência atingiu o limiar de RN14 (20% ou 3 km, o que for maior — ou o valor configurado pelo tenant, HU11) e `justificativaDivergencia` não foi enviada ou está vazia. **Não é um erro fatal** — o fluxo de HU06/HU07 deve reapresentar a mesma tela ao motorista pedindo a justificativa e reenviar esta chamada, sem indicar falha na conclusão da entrega.
- **Erros**:
  - `404` — entrega sem trajeto iniciado.
  - `409` — trajeto já encerrado.

**Notas**:
- Não existe endpoint de atualização (`PUT`/`PATCH`) para `CalculoRota` ou `CheckpointGps` — cada um é criado uma vez e nunca editado; um recálculo de rota sempre cria um novo `CalculoRota` (ver `POST /api/v1/entregas/{entregaId}/rotas/selecionar`, contrato de HU03, `../../HU03-calcular-e-escolher-rota/contracts/rota-api.md`, agora reutilizável a qualquer momento da execução, não só antes de iniciar a viagem).
- O limiar de divergência usado por `POST .../encerrar` é lido da configuração do tenant (HU11); na ausência de configuração própria, usa o padrão do sistema (20% ou 3 km, o que for maior).
