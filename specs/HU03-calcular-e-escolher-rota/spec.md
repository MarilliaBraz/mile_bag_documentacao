# Feature Specification: HU03 — Calcular e recalcular a rota da entrega

**Feature Branch**: `HU03-calcular-e-escolher-rota`

**Created**: 2026-08-20

**Regenerated**: 2026-09-09 — permite recálculo a qualquer momento da execução e confirma navegação sempre interna (sem handoff a app externo). Ver nota de origem abaixo.

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU03-calcular-e-escolher-rota.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF03), `../../requisitos/05-regras-interface.md` (RI03), `../../requisitos/04-regras-dominio.md` (RD04). Spec guarda-chuva: `../001-milebag-user-stories/spec.md`. Depende de HU02 (`../HU02-autoatribuir-entrega/spec.md`) já concluída. HU04 (`../HU04-iniciar-viagem-rota-congelada/spec.md`) consome cada cálculo desta HU como um `CalculoRota` do trajeto, inclusive os feitos após o início da viagem.

**Nota de origem (2026-09-09):** esta spec assumia implicitamente que o cálculo de rota só acontecia antes de iniciar a viagem, e não definia se a navegação delegava a um app externo. A administração/product owner decidiu: (a) a navegação acontece sempre dentro do próprio app, nunca abrindo um app de mapas externo; (b) como efeito colateral direto dessa decisão, o motorista pode recalcular a rota livremente durante toda a execução da viagem, não só antes de partir — ver `../../evidencias/analise-fluxograma-ativmob.md` §3.2 e `../../sessao/2026-09-09.md`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Calcular e recalcular a rota da entrega (Priority: P1)

Como motorista, eu quero ver as rotas sugeridas até o endereço de entrega, com distância, tempo e pedágios, e poder recalcular a rota sempre que precisar durante o trajeto, para que eu possa escolher a rota mais adequada, traçar uma rota própria, ou me adaptar a problemas reais na estrada sem depender de um app externo.

**Why this priority**: É pré-requisito direto do registro do trajeto real (HU04): sem uma rota calculada, não há o que registrar. Também é onde o motorista ganha autonomia operacional em campo — inclusive para reagir a imprevistos durante a viagem, não só antes de partir.

**Independent Test**: Pode ser testada com uma entrega já autoatribuída (HU02), solicitando o cálculo de rota e validando que distância, tempo e pedágios aparecem corretamente para o endereço do BDO; e, com uma viagem já iniciada (HU04), solicitando um recálculo e validando que o cálculo anterior permanece no histórico do trajeto.

**Acceptance Scenarios**:

1. **Given** que uma entrega está autoatribuída ao motorista, **When** ele solicita o cálculo da rota até o endereço de entrega, **Then** o sistema apresenta ao menos uma rota sugerida com distância, tempo estimado e trechos com pedágio identificados, exibida dentro do próprio app.
2. **Given** que mais de uma rota alternativa está disponível, **When** o motorista revisa as opções, **Then** ele pode selecionar qualquer uma delas como a rota da entrega.
3. **Given** que nenhuma das rotas sugeridas atende à situação real do motorista, **When** ele opta por traçar uma rota própria, **Then** o sistema permite o traçado manual e solicita uma justificativa para o registro.
4. **Given** que a viagem já foi iniciada (HU04) e está em execução, **When** o motorista solicita um novo cálculo de rota (ex.: por causa de um desvio), **Then** o sistema apresenta as novas opções e, ao ser selecionada, o cálculo é adicionado ao histórico do trajeto (HU04) sem apagar o cálculo anterior.

### Edge Cases

- O que acontece quando o endereço do BDO não pode ser geocodificado (endereço incompleto ou não localizado)? O motorista deve poder ajustar manualmente o ponto de entrega no mapa antes de calcular a rota.
- O que acontece quando não há cobertura de dados de mapa suficiente na região (área rural, por exemplo)? O motorista deve poder traçar rota própria mesmo sem rota sugerida disponível.
- O que acontece quando o serviço de rotas está fora do ar? O motorista vê que o serviço está indisponível, e não "nenhuma rota encontrada", para saber que pode recalcular em alguns minutos; enquanto isso, pode traçar rota própria.
- O que acontece se o motorista solicitar o cálculo de rota mais de uma vez antes de iniciar a viagem? Cada novo cálculo substitui a proposta anterior na tela — nada é registrado no trajeto até o início da viagem (HU04).
- O que acontece se o motorista solicitar o cálculo de rota várias vezes **depois** de iniciar a viagem? Cada cálculo selecionado é adicionado ao histórico do trajeto (HU04); nenhum cálculo anterior é apagado, e não há limite de recálculos.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST calcular, a partir do endereço de entrega do BDO, ao menos uma rota sugerida com distância, tempo estimado e trechos com pedágio.
- **FR-002**: O sistema MUST apresentar rotas alternativas quando existir mais de uma opção viável.
- **FR-003**: O sistema MUST permitir ao motorista selecionar uma das rotas sugeridas como a rota da entrega.
- **FR-004**: O sistema MUST permitir ao motorista traçar uma rota própria, diferente das sugeridas.
- **FR-005**: O sistema MUST solicitar uma justificativa do motorista ao optar por rota própria (distinta da justificativa de divergência de RN14/HU04, que é sobre o resultado final do trajeto, não sobre a escolha no momento do cálculo).
- **FR-006**: O sistema MUST permitir o ajuste manual do ponto de entrega no mapa quando o endereço não puder ser geocodificado automaticamente.
- **FR-007**: O sistema MUST permitir ao motorista repetir o cálculo de rota (FR-001–FR-006) a qualquer momento durante a execução da viagem, não só antes de iniciá-la, sem exigir aprovação prévia.
- **FR-008**: O sistema MUST exibir o mapa e as rotas dentro do próprio aplicativo, e a rota, a quilometragem, o pedágio e a cobrança MUST vir sempre dos cálculos do próprio sistema. Durante a viagem, o app MAY oferecer um botão que abre o Waze já navegando até o endereço de entrega (só a navegação por voz e o desvio de trânsito vão para o app externo; a rota registrada não muda). *Revisado em 2026-11-22: antes o FR-008 proibia qualquer app de mapas externo.*

### Key Entities

- **Rota (proposta)**: Opção de trajeto calculada para uma entrega, com distância, tempo estimado e trechos com pedágio. Antes do início da viagem, é substituída a cada novo cálculo. Depois do início da viagem (HU04), cada proposta selecionada vira um `CalculoRota` permanente no histórico do trajeto — ver `../HU04-iniciar-viagem-rota-congelada/data-model.md`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Para entregas com endereço geocodificável, ao menos uma rota sugerida é apresentada em praticamente todas as solicitações.
- **SC-002**: O motorista consegue concluir a escolha da rota (sugerida ou própria) em uma única tela, sem alternar entre múltiplas telas para comparar as opções.
- **SC-003**: O motorista consegue recalcular a rota a qualquer momento da execução, sem qualquer bloqueio do sistema, em 100% das tentativas.

## Assumptions

- O cálculo de rota depende de um serviço de mapas com cobertura da região de atuação do tenant; a qualidade da cobertura fora dessa região está fora do escopo de garantia desta HU.
- A rota própria traçada pelo motorista é aceita sem validação automática de plausibilidade nesta fase — a justificativa textual é o único controle previsto no momento da escolha (FR-005); a verificação de divergência do resultado final acontece depois, no encerramento (RN14/HU04).
- Não há limite de quantas vezes o motorista pode recalcular a rota durante a execução — o volume de `CalculoRota` gerado é responsabilidade de HU04 (armazenamento e consolidação), não desta HU.
