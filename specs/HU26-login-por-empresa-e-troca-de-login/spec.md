# Feature Specification: HU26 — Login direto à empresa certa e troca de login

**Feature Branch**: `HU26-login-por-empresa-e-troca-de-login`

**Created**: 2026-09-24

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart)

**Origem**: limites registrados em HU22/HU23 — o login procurava o usuário **tentando cada empresa** (custo proporcional ao número de empresas, incluindo logins inexistentes) e o login de um motorista **não podia ser trocado**. **Não existe HU de origem em `../../HUs/`**.

## User Scenarios & Testing

### User Story 1 - O login vai direto à empresa do usuário (Priority: P1)

1. **Given** vários tenants, **When** um usuário entra, **Then** a API consulta a tabela `usuario_login` (login em minúsculas → empresa) e lê a conta **só** no tenant dela; nenhum outro tenant é visitado.
2. **Given** um login inexistente, **Then** a resposta é o mesmo 401 de sempre, sem varrer nada (e com o hash falso para não denunciar pelo tempo).
3. **Given** qualquer criação, troca ou remoção de conta (pela API, por convite, pelo seed ou por SQL), **Then** o mapa acompanha na mesma transação — é mantido por **trigger** de `usuario`, não por código.

### User Story 2 - O administrador troca o login de um motorista (Priority: P2)

1. **Given** um motorista, **When** o administrador informa um login novo, **Then** ele passa a entrar com o novo e o antigo deixa de valer (401), e o antigo fica livre para outro cadastro.
2. **Given** um login já usado por qualquer conta (de qualquer empresa ou pela plataforma, ignorando maiúsculas), **Then** 409; só trocar a caixa das letras é permitido.
3. **Given** um pedido de "esqueci minha senha" ainda pendente (o link foi para o e-mail antigo), **When** o login muda, **Then** o pedido é cancelado.

## Requirements

- **FR-001**: `usuario_login (login PK, tenant_id, usuario_id)` (V32), sem RLS, preenchida a partir de `usuario` na migração e mantida por trigger `AFTER INSERT OR UPDATE OF email OR DELETE`. `AutenticacaoService` deixa de depender de `TenantService.listarTodosOsIds`.
- **FR-002**: `PATCH /api/v1/motoristas/{id}` aceita `login` (ver `../HU23-cadastrar-motoristas/contracts/motoristas-api.md`); só motoristas são alterados por aí (administrador → 404).

## Notas / limites conhecidos

- **A migração V32 lê `usuario` com `row_security = off`:** com o dono superusuário/`BYPASSRLS` funciona; sem isso **falha alto** (em vez de copiar zero linhas por causa da RLS forçada e deixar todo mundo sem conseguir entrar). Em produção, rode-a com uma conta que possa ler `usuario`.
- O mapa depende do trigger: se alguém desabilitar triggers (`session_replication_role = replica`) e mexer em `usuario`, o mapa diverge.
- A troca de login vale só para motoristas; o login do administrador da empresa vem do convite e o da plataforma é de configuração.
