# Contrato de API: Motoristas (HU23)

**Autenticação**: JWT de administrador da empresa (`ADMINISTRADOR_TENANT`). Sempre escopado ao tenant do token.

## `GET /api/v1/motoristas`
- **200**: `[{ id, nome, login, ativo, criadoEm }]`, ordenado por nome. Inclui os desativados. `nome` cai no login em contas sem nome.

## `POST /api/v1/motoristas`
- **Request**: `{ nome, login, senha }` (`senha` com ao menos 8 caracteres).
- **201**: o motorista criado. **400**: campo obrigatório ausente ou senha curta. **409**: login já existe no sistema.

## `PATCH /api/v1/motoristas/{id}`
- **Request**: `{ ativo: boolean }`. **200**: o motorista. **404**: id inexistente, de outra empresa ou de conta que não é motorista.

## `PUT /api/v1/motoristas/{id}/senha`
- **Request**: `{ senha }` (ao menos 8 caracteres). **204**. **400** senha curta. **404** como acima.
