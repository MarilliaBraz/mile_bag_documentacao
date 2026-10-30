# Feature Specification: HU04 — Iniciar a viagem e registrar o trajeto real

**Feature Branch**: `HU04-iniciar-viagem-rota-congelada`

**Created**: 2026-08-20

**Regenerated**: 2026-09-09 — substitui o modelo de "rota congelada" por trajeto reconstruído (ver nota de origem abaixo). Nome da branch/pasta mantido por continuidade histórica.

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU04-iniciar-viagem-rota-congelada.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF03, RF04), `../../requisitos/03-regras-negocio.md` (RN02, RN14), `../../requisitos/04-regras-dominio.md` (RD04). Spec guarda-chuva: `../001-milebag-user-stories/spec.md`. Depende de HU03 (`../HU03-calcular-e-escolher-rota/spec.md`). Depende também dos marcos de progresso e checkpoints de GPS de HU19/HU20 (`../../HUs/motorista/HU20-registrar-marcos-progresso-entrega.md`), ainda sem ciclo spec-kit próprio nesta data.

**Nota de origem (2026-09-09):** esta spec descrevia originalmente um snapshot de rota imutável, travado no início da viagem (RN02/RD04 antigas). A administração/product owner decidiu remover essa trava — o motorista precisa poder alterar a rota livremente durante a execução por causa de problemas reais na estrada (trânsito, obras, desvios) —, mantendo a necessidade original de a empresa conferir a quilometragem realmente percorrida para o financeiro do motorista e do tenant. Ver `../../evidencias/analise-fluxograma-ativmob.md` §3.2 e `../../sessao/2026-09-09.md`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Iniciar a viagem e recalcular a rota livremente (Priority: P1)

Como motorista, eu quero iniciar a viagem e poder ajustar a rota sempre que precisar durante o trajeto, para que eu consiga lidar com problemas reais na estrada sem ficar travado numa rota única, e a empresa ainda consiga conferir a quilometragem que eu realmente rodei.

**Why this priority**: É o requisito que resolve o problema central do projeto — a ausência de rastreabilidade do cálculo de pagamento — sem impor uma rigidez que não reflete a realidade da estrada. Sem o registro do trajeto real, o valor pago ao motorista fica sujeito a disputa; sem a liberdade de recalcular, o motorista fica impedido de reagir a imprevistos.

**Independent Test**: Pode ser testada com uma rota já selecionada (HU03), iniciando a viagem, recalculando a rota ao menos uma vez durante a execução, e verificando que o trajeto final reflete a sequência completa de cálculos e checkpoints, sem que nenhum registro anterior tenha sido apagado.

**Acceptance Scenarios**:

1. **Given** que uma rota foi selecionada para a entrega (HU03), **When** o motorista inicia a viagem, **Then** o sistema registra o ponto de partida (coordenadas GPS e horário) e marca o cálculo de rota usado como a "rota inicialmente sugerida" — a referência para comparação de divergência (RN14).
2. **Given** que a viagem está em execução, **When** o motorista recalcula a rota (HU03) por causa de um desvio, **Then** o novo cálculo é adicionado ao histórico do trajeto (RD04) sem apagar ou alterar os cálculos anteriores.
3. **Given** que a entrega está sendo encerrada (comprovante ou ocorrência), **When** a quilometragem total (ida + volta) do trajeto consolidado diverge da rota inicialmente sugerida em pelo menos 20% ou 3 km — o que for maior (RN14, limiar configurável por tenant) —, **Then** o sistema exige que o motorista informe uma justificativa antes de permitir o encerramento, sem bloquear a conclusão da entrega.
4. **Given** que uma entrega foi encerrada, **When** o valor a pagar por ela é consultado, **Then** ele é sempre reconstituível a partir, exclusivamente, da sequência de cálculos de rota e checkpoints de GPS registrados durante a execução — nunca de um valor recalculado do zero.

### Edge Cases

- O que acontece com a viagem quando o motorista registra uma ocorrência (HU07) e a entrega volta para nova tentativa? A viagem daquela tentativa é encerrada e vinculada à ocorrência; a nova tentativa, do mesmo ou de outro motorista, inicia uma viagem nova. Só pode haver uma viagem em andamento por entrega; as encerradas formam o histórico das tentativas.
- O que acontece se o motorista tentar iniciar a viagem sem ter selecionado uma rota antes? O sistema deve impedir o início da viagem e indicar que uma rota precisa ser selecionada primeiro (HU03).
- O que acontece se o motorista tentar iniciar a viagem de uma entrega que já tem uma viagem iniciada? O sistema deve impedir um segundo início, mantendo o trajeto já em andamento como o válido.
- O que acontece se não houver praça de pedágio cadastrada para um trecho identificado na rota? O trajeto deve continuar sendo registrado mesmo assim, sinalizando o trecho sem valor de pedágio cadastrado para tratamento posterior pelo administrador do tenant.
- O que acontece se o GPS estiver indisponível no momento de um checkpoint (partida, marco de progresso ou comprovante)? O sistema não pode bloquear o motorista por causa disso — o checkpoint fica registrado como ausente, e a consolidação final usa os dados de cálculo de rota disponíveis (que não dependem do checkpoint específico faltante).
- O que acontece se o motorista recalcular a rota muitas vezes na mesma viagem? Não há limite de recálculos — todos ficam no histórico do trajeto; o volume de registros é uma característica esperada do modelo, não um erro.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST permitir iniciar a viagem somente a partir de uma entrega com rota já selecionada (HU03).
- **FR-002**: O sistema MUST registrar, ao iniciar a viagem, o ponto de partida (coordenadas GPS e horário) e marcar o cálculo de rota usado nesse momento como a rota inicialmente sugerida (referência de RN14).
- **FR-003**: O sistema MUST permitir ao motorista recalcular a rota (HU03) quantas vezes forem necessárias durante a execução da viagem, sem bloqueio prévio ou aprovação.
- **FR-004**: O sistema MUST preservar, no histórico do trajeto, cada cálculo de rota já utilizado — nenhum recálculo pode apagar ou sobrescrever um cálculo anterior.
- **FR-005**: O sistema MUST impedir o início de uma segunda viagem para uma entrega que já tenha uma viagem iniciada.
- **FR-006**: O sistema MUST registrar checkpoints de GPS nos marcos de progresso da entrega ("a caminho", "chegada" — RF19) e no comprovante final ou ocorrência (RD06/RD07), compondo, junto aos cálculos de rota, a sequência que reconstrói o trajeto real (RD04).
- **FR-007**: O sistema MUST consolidar, ao encerrar a entrega, a quilometragem, o pedágio e o tempo finais a partir da sequência completa de cálculos de rota e checkpoints registrados.
- **FR-008**: O sistema MUST comparar a quilometragem total consolidada (ida + volta) com a da rota inicialmente sugerida (FR-002); quando a divergência atingir pelo menos 20% ou 3 km — o que for maior, limiar configurável por tenant (HU11/RN14) —, o sistema MUST exigir uma justificativa do motorista antes de permitir o encerramento da entrega, sem bloquear a conclusão.
- **FR-009**: O sistema MUST permitir a reconstituição do valor a pagar por uma entrega exclusivamente a partir da sequência de cálculos de rota e checkpoints registrados no trajeto — nunca de uma nova consulta ao serviço de mapas feita após o encerramento.
- **FR-010**: O sistema MUST sinalizar, no trajeto, qualquer trecho com pedágio identificado que não tenha valor cadastrado, sem impedir o início ou a continuidade da viagem.

### Key Entities

- **Trajeto da viagem** (substitui a antiga "Viagem / snapshot de rota"): sequência de registros associados a uma Entrega, composta por cálculos de rota e checkpoints de GPS. Nenhum registro individual é imutável antes do encerramento; a sequência inteira é preservada. Ao encerrar, é consolidada em quilometragem, pedágio e tempo finais — base exclusiva do cálculo de pagamento (ver `../001-milebag-user-stories/spec.md`).
- **Cálculo de rota**: um registro datado dentro do trajeto (km ida/volta, pedágios identificados, tempo estimado), gerado por HU03 cada vez que o motorista calcula ou recalcula a rota. O primeiro cálculo da viagem é a "rota inicialmente sugerida", referência de RN14.
- **Checkpoint de GPS**: coordenadas e horário capturados num momento específico da execução — partida, marco de progresso ("a caminho"/"chegada", RF19) ou comprovante/ocorrência (RD06/RD07). Pode estar ausente sem bloquear o fluxo.
- **Justificativa de divergência**: texto informado pelo motorista quando a divergência de RN14 é atingida, vinculado ao trajeto, para conferência posterior do administrador do tenant.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% das viagens iniciadas têm o ponto de partida e o primeiro cálculo de rota (rota inicialmente sugerida) registrados no momento do início.
- **SC-002**: O motorista consegue recalcular a rota durante a execução sem qualquer bloqueio do sistema, em 100% das tentativas.
- **SC-003**: O valor a pagar por qualquer entrega concluída pode ser recalculado, a qualquer momento, obtendo exatamente o mesmo resultado, a partir da sequência de cálculos de rota e checkpoints registrados.
- **SC-004**: Toda entrega cuja quilometragem final divirja da rota inicialmente sugerida em 20% ou 3 km (o que for maior) tem uma justificativa registrada antes do encerramento, em 100% dos casos.

## Assumptions

- O momento de "início da viagem" é uma ação explícita do motorista (não implícito ao selecionar a rota em HU03), permitindo que ele reveja a seleção antes de partir.
- A justificativa de divergência (RN14) é texto livre informado pelo motorista — não há, nesta versão, um catálogo padronizado como o de ocorrências (RD07); pode ser revisitado se o volume de justificativas indicar padrões repetidos.
- O limiar de divergência (20% ou 3 km, o que for maior) e sua configuração por tenant (HU11) são tratados fora desta feature, em HU11/RF13 — esta spec assume que o valor vigente do tenant está disponível para consulta no momento do encerramento.
- O tratamento do trecho sem pedágio cadastrado (Edge Case) é resolvido operacionalmente pelo administrador do tenant após o fato, sem bloquear a operação do motorista em campo.
- A ausência pontual de um checkpoint de GPS (falha de sinal) não invalida o trajeto — a consolidação final usa os cálculos de rota disponíveis, que não dependem de um checkpoint específico.
