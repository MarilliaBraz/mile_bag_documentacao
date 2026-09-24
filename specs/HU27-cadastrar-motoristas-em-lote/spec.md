# Feature Specification: HU27 — Cadastrar motoristas em lote

**Feature Branch**: `HU27-cadastrar-motoristas-em-lote`

**Created**: 2026-09-24

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart)

**Origem**: limite registrado em HU23 ("sem importação em lote"). **Não existe HU de origem em `../../HUs/`**.

## User Scenarios & Testing

1. **Given** uma lista de motoristas (`nome;login[;senha]`, uma por linha, colada de uma planilha), **When** o administrador cadastra o lote, **Then** cada linha é criada **de forma independente**: as que falham (login já existente, nome vazio, senha curta, login repetido no próprio lote) aparecem com o motivo e as outras são criadas.
2. **Given** uma linha sem senha, **Then** o sistema gera uma de 12 caracteres (sem caracteres ambíguos) que aparece **só na resposta** — não fica guardada em claro nem no log — e a tela oferece baixar um CSV com elas.
3. **Given** mais de 100 linhas ou nenhuma, **Then** 400.
4. **Given** um motorista (papel), **Then** 403.

## Requirements

- **FR-001**: `POST /api/v1/motoristas/lote` (administrador da empresa) — contrato em `contracts/motoristas-lote-api.md`. 200 sempre que o pedido é válido, mesmo com linhas que falharam.
- **FR-002**: cada linha usa as mesmas regras de `POST /motoristas` (HU23): login único no sistema, senha mínima de 8 caracteres.

## Notas / limites conhecidos

- Não é transacional: se o pedido cair no meio, as linhas já processadas ficam criadas (a tela recarrega a lista e o motorista já cadastrado dá "login já existe" se o lote for reenviado).
- 100 linhas por pedido: cada cadastro faz um hash BCrypt (~100 ms).
- O CSV baixado contém senhas em texto: é para entregar aos motoristas e descartar. Não há envio automático (por e-mail/SMS) das senhas.
