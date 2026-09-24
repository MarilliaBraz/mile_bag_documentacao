# Feature Specification: HU24 — Pedágio por praça na rota

**Feature Branch**: `HU24-pedagio-por-praca-na-rota`

**Created**: 2026-09-24

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart; ver Notas)

**Origem**: limitação registrada desde HU03/HU04/HU12: o motor de rotas (Valhalla) só diz "esta rota tem pedágio", sem dizer **qual praça**, então o trajeto guardava um sinalizador genérico e todo item de fechamento com pedágio saía **pendente** (`pedagio identificado no trajeto sem praca de pedagio cadastrada vinculavel`), a menos que o motorista corrigisse o valor à mão (HU17). O `PracaPedagioService` já tinha `valorVigenteEm`/`calcularReembolso` "sem chamador". **Não existe HU de origem em `../../HUs/`**; convém promover a uma HU formal em `../../HUs/administrador-tenant/`.

## User Scenarios & Testing

### User Story 1 - O reembolso de pedágio sai calculado quando a rota passa por praças cadastradas (Priority: P1)

**Acceptance Scenarios**:

1. **Given** uma praça cadastrada com **localização** (latitude/longitude), **When** o motorista calcula a rota e o traçado passa a até 150 m dela, **Then** a alternativa lista a praça (nome e valor vigente por passagem) e conta como "com pedágio", **mesmo que o OpenStreetMap não marque pedágio naquele trecho**.
2. **Given** uma alternativa que não passa por nenhuma praça cadastrada, **When** o motor de rotas diz que há pedágio, **Then** a tela avisa "nenhuma praça cadastrada neste trecho: o reembolso ficará pendente" (comportamento anterior preservado).
3. **Given** a viagem iniciada, **When** o cálculo da rota é registrado, **Then** o **valor vigente de cada praça naquela data é congelado** no trajeto; mudar o valor da praça depois não altera a viagem (RN06/FR-007 do spec-mãe).
4. **Given** um trajeto encerrado com todas as praças valoradas, **When** o fechamento é gerado, **Then** o reembolso do pedágio é a soma dos valores por passagem **× 2** (ida e volta, RN06) e o item fica `CALCULADO`. Uma praça sem valor vigente na data (ou um trecho genérico sem praça) mantém o item `PENDENTE`.
5. **Given** que o motorista desenha uma rota própria, **Then** as praças por onde o traçado manual passa também são detectadas.
6. **Given** que o administrador cadastra ou edita uma praça, **Then** pode informar (ou corrigir, ou remover) a localização; latitude e longitude vêm juntas e dentro dos limites do globo (400 caso contrário).

## Requirements

- **FR-001**: `praca_pedagio` ganha `latitude`/`longitude` opcionais (V30, com `CHECK` de as duas juntas e dentro dos limites); `POST /pracas-pedagio` aceita os dois campos e `PUT /pracas-pedagio/{id}/localizacao` os define (ou remove com as duas nulas) — contrato em `contracts/pedagio-por-praca-api.md`.
- **FR-002**: `RoutingClient` passa a devolver também o traçado de cada alternativa (`legs[].shape`, polyline de precisão 6, decodificada em `Polyline6`); `GeometriaRota` mede a distância ponto–traçado por projeção plana local.
- **FR-003**: `RotaService` anexa a cada alternativa (e à rota própria) as praças a até `milebag.pedagio.raio-deteccao-metros` (padrão 150 m) do traçado; `RotaAlternativa.pracasPedagio` nunca é nulo (propostas antigas não tinham o campo).
- **FR-004**: `ViagemService` grava um `TrechoPedagio` por praça (`pracaId`, `valorUnitario` congelado); `AjusteViagemService` calcula o pedágio original como soma × 2 só se todas as praças estão valoradas.
- **FR-005**: valores em dinheiro do item de fechamento saem com 2 casas já na resposta do `POST` (antes só o banco arredondava: 233,216 no resumo e 233,22 nas consultas).

## Notas / limites conhecidos

- **Só detecta praças cadastradas com localização.** Praça sem localização, ou pedágio que o cadastro não conhece, não é detectado: a rota com `has_toll` e nenhuma praça detectada continua gerando item pendente. Se o traçado passa por várias praças e só algumas estão cadastradas, o reembolso calculado cobre só as cadastradas (não há como saber das outras).
- A precisão depende da coordenada informada: o raio de 150 m tolera o erro de um clique no mapa, mas uma praça digitada longe da pista não é detectada, e uma vizinha de um viaduto pode ser detectada sem que a rota a use.
- O reembolso assume a volta simétrica (mesmas praças na ida e na volta), como o resto do cálculo de quilometragem (RN06).
- Sem seletor de localização em mapa: a tela pede latitude/longitude (copiadas de um mapa).
