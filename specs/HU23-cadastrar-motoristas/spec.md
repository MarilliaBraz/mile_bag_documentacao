# Feature Specification: HU23 — Cadastrar motoristas

**Feature Branch**: `HU23-cadastrar-motoristas`

**Created**: 2026-09-24

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart; ver Notas)

**Origem**: lacuna encontrada ao implementar o login (HU22): nenhuma HU cria motoristas, então só o motorista de desenvolvimento conseguia entrar, e as telas de tarifa por motorista e de fechamento só mostravam UUID. **Não existe HU de origem em `../../HUs/`**; convém promover a uma HU formal em `../../HUs/administrador-tenant/`.

## User Scenarios & Testing

### User Story 1 - Administrador cadastra e gerencia os motoristas da empresa (Priority: P1)

**Acceptance Scenarios**:

1. **Given** que sou administrador da empresa, **When** cadastro um motorista com nome, login e senha inicial (mínimo 8 caracteres), **Then** ele passa a entrar no app do motorista com esse login e aparece na lista.
2. **Given** um login já usado por qualquer conta do sistema (de qualquer empresa ou da plataforma, ignorando maiúsculas/minúsculas), **When** tento cadastrar outro com ele, **Then** recebo 409 — o login de entrada não informa a empresa, então precisa ser único no sistema todo.
3. **Given** um motorista, **When** o desativo, **Then** ele não consegue mais entrar (mesmo 401 de senha errada) e a conta, as entregas e os ajustes dele são preservados; ao reativar, volta a entrar.
4. **Given** um motorista, **When** redefino a senha, **Then** a antiga deixa de valer e a nova vale (não há "esqueci minha senha").
5. **Given** que abro a tela de tarifas ou de fechamento, **Then** vejo o **nome** do motorista (seletor no lugar do UUID), com o id abreviado só como reserva.
6. **Given** um administrador (ou outro papel que não motorista), **When** tento desativar/redefinir a senha dele por aqui, **Then** recebo 404 como se não existisse.

## Requirements

- **FR-001**: `GET/POST /api/v1/motoristas`, `PATCH /api/v1/motoristas/{id}` (`ativo`) e `PUT /api/v1/motoristas/{id}/senha`, restritos ao administrador da empresa (contrato em `contracts/motoristas-api.md`).
- **FR-002**: Motorista é um `Usuario` com papel `MOTORISTA` (V28 acrescenta `nome` e `ativo`); o id é o `sub` do JWT, o mesmo que as entregas e fechamentos já guardam.
- **FR-003**: Senha só como hash BCrypt; mínimo 8 caracteres.

## Notas / limites conhecidos

- Desativar não derruba um token já emitido: vale até expirar (60 min por padrão).
- A checagem de login único percorre os tenants (mesma estratégia do login) e tem janela de corrida entre dois cadastros simultâneos; um índice único global (login → tenant) resolveria e valeria junto de qualquer revisão do login.
- O limite de "motoristas ativos" do plano (HU16) continua contando motoristas com entregas (`EntregaService.contarMotoristasAtivos`), não as contas cadastradas aqui — o número do plano ainda não reflete este cadastro.
- Não há exclusão de motorista (só desativar), nem edição de nome/login, nem importação em lote.
