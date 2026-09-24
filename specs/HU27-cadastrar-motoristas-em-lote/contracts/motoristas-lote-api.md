# Contrato de API: Motoristas em lote (HU27)

## `POST /api/v1/motoristas/lote`
- Administrador da empresa. **Request**: `{ motoristas: [{ nome, login, senha? }] }` — de 1 a 100 linhas; `senha` ausente ou vazia pede senha gerada.
- **200**: `{ criados, comErro, resultados: [{ linha, nome, login, criado, mensagem, id, senhaGerada }] }` — `linha` começa em 1; `mensagem` traz o motivo quando `criado = false`; `senhaGerada` só vem quando o sistema gerou a senha (uma única vez).
- **400**: lote vazio ou com mais de 100 linhas. **403**: papel diferente de administrador da empresa.
