# Contrato de API: Praças de Pedágio (HU10)

**Autenticação**: token com claim de tenant; perfil exigido: administrador do tenant (leitura também permitida à aplicação do motorista, para exibir pedágios na escolha de rota — HU03 do spec-mãe).

## `POST /api/v1/pracas-pedagio`

Cadastra uma nova praça de pedágio, já com seu primeiro valor.

- **Request**: `nome`, `valor`, `vigenteDesde` e, opcionalmente, `latitude`/`longitude` (juntas — HU24).
- **Response 201**: praça criada, com `id`.

> HU24: a localização (`PUT /{id}/localizacao`) é o que permite detectar a praça nas rotas; ver `../../HU24-pedagio-por-praca-na-rota/`.

## `GET /api/v1/pracas-pedagio`

Lista as praças de pedágio do tenant autenticado, com o valor atualmente vigente de cada uma.

- **Response 200**: lista de praças (`id`, `nome`, `valorVigente`, `vigenteDesde`, `latitude`, `longitude`, `cidade`).

> V57 (2026-11-22): `cidade` ("Cidade/UF") é descoberta pela localização, no cadastro e em `PUT /{id}/localizacao`. É só informativa: fica nula sem localização ou se o serviço de mapa não achar a cidade, e a localização é gravada mesmo assim. Praças localizadas antes da V57 ficam sem cidade até a localização ser gravada de novo.

## `PUT /api/v1/pracas-pedagio/{id}/nome`

Corrige o nome de uma praça (ajustes de 2026-11-22). Só o administrador do tenant.

- **Request**: `{ nome }` (espaços das pontas são removidos).
- **Response 200**: a praça atualizada, no mesmo formato da listagem.
- **Erros**: `400` — nome vazio; `404` — praça inexistente ou de outro tenant.
- As viagens já encerradas guardam o nome da época (no trecho de pedágio congelado); as próximas rotas e viagens usam o nome novo.

## `GET /api/v1/pracas-pedagio/{id}/valores`

Lista o histórico completo de valores de uma praça.

- **Response 200**: lista de `{ valor, vigenteDesde }`, ordenada por `vigenteDesde` decrescente.

## `POST /api/v1/pracas-pedagio/{id}/valores`

Cadastra um novo valor de vigência para uma praça já existente.

- **Request**: `valor`, `vigenteDesde`.
- **Response 201**: novo valor criado.
- **Erros**:
  - `400` — `vigenteDesde` anterior ou igual à `vigenteDesde` do valor vigente mais recente (FR-005).
  - `404` — praça inexistente ou pertencente a outro tenant.

## `GET /api/v1/pracas-pedagio/{id}/valor-em?data=AAAA-MM-DD`

Consulta o valor vigente de uma praça em uma data específica — usado pelo serviço de congelamento de rota (spec-mãe, FR-007) e pelo fechamento (HU12).

- **Response 200**: `{ valor, vigenteDesde }`.
- **Erros**: `404` — praça sem nenhum valor vigente até a data informada.
