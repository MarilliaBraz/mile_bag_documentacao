# Contrato de API: Motoristas (HU23)

**Autenticação**: JWT de administrador da empresa (`ADMINISTRADOR_TENANT`). Sempre escopado ao tenant do token.

## `GET /api/v1/motoristas`
- **200**: `[{ id, nome, login, ativo, criadoEm }]`, ordenado por nome. Inclui os desativados. `nome` cai no login em contas sem nome.

## `POST /api/v1/motoristas`
- **Request**: `{ nome, login, senha }` (`senha` com ao menos 8 caracteres).
- **201**: o motorista criado. **400**: campo obrigatório ausente ou senha curta. **409**: login já existe no sistema.

## `PATCH /api/v1/motoristas/{id}`
- **Request**: `{ nome?: string, login?: string, ativo?: boolean }` — ao menos um. **Trocar o login (HU26)**: continua único no sistema todo (409), o antigo deixa de valer e um pedido de "esqueci minha senha" pendente é cancelado; só mudar a caixa das letras é permitido. Desativar **revoga as sessões já emitidas** (o token antigo passa a dar 403, inclusive depois de reativar; é preciso entrar de novo). **200**: o motorista. **400**: nenhum campo, ou nome vazio. **404**: id inexistente, de outra empresa ou de conta que não é motorista.

## `PUT /api/v1/motoristas/{id}/senha`
- **Request**: `{ senha }` (ao menos 8 caracteres). **204**. Também revoga as sessões já emitidas do motorista. **400** senha curta. **404** como acima.
