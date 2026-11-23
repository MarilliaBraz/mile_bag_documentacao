# Contrato de API: Motoristas (HU23)

**Autenticação**: JWT de administrador da empresa (`ADMINISTRADOR_TENANT`). Sempre escopado ao tenant do token.

## `GET /api/v1/motoristas`
- **200**: `[{ id, nome, login, ativo, criadoEm, baseId, ocultarTarifa }]`, ordenado por nome. Inclui os desativados. `nome` cai no login em contas sem nome.

## `POST /api/v1/motoristas`
- **Request**: `{ nome, login, senha, baseId, ocultarTarifa? }` (`senha` com ao menos 8 caracteres; `ocultarTarifa` ausente = o motorista vê a tarifa).
- **201**: o motorista criado. **400**: campo obrigatório ausente ou senha curta. **409**: login já existe no sistema.

## `PATCH /api/v1/motoristas/{id}`
- **Request**: `{ nome?: string, login?: string, ativo?: boolean, baseId?: uuid, ocultarTarifa?: boolean }` — ao menos um. **Trocar o login (HU26)**: continua único no sistema todo (409), o antigo deixa de valer e um pedido de "esqueci minha senha" pendente é cancelado; só mudar a caixa das letras é permitido. Desativar **revoga as sessões já emitidas** (o token antigo passa a dar 403, inclusive depois de reativar; é preciso entrar de novo). **200**: o motorista. **400**: nenhum campo, ou nome vazio. **404**: id inexistente, de outra empresa ou de conta que não é motorista.

> **V58 (2026-11-23) — tarifa oculta por motorista**: com `ocultarTarifa = true`, o relatório quinzenal desse motorista não traz a tarifa (vem `tarifaAplicada: null` e `tarifaOculta: true`), marca as entregas na cidade da base (`cidadeBase`, exibida como "Entrega local") e mantém km e pedágio; o histórico de correções esconde as de tarifa e a correção de tarifa é recusada (400). Substitui a opção geral da empresa (V56), que foi removida — quem a tinha ligado teve todos os motoristas marcados. O fechamento da empresa não muda.

## `PUT /api/v1/motoristas/{id}/senha`
- **Request**: `{ senha }` (ao menos 8 caracteres). **204**. Também revoga as sessões já emitidas do motorista. **400** senha curta. **404** como acima.
