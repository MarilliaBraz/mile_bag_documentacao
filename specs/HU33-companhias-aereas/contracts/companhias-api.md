# Contrato de API: Companhias aéreas e funcionários (HU33)

## Administrador da plataforma

### `POST /api/v1/plataforma/companhias-aereas`
- **Request**: `{ identificador, nome, codigoIata, emailAdministrador }`.
- **201** `CompanhiaAereaResponse`: `{ id, identificador, nome, codigoIata, criadoEm }`; o convite do primeiro administrador é enviado na mesma transação (HU15).
- **400**: campo ausente, código IATA fora do formato, e-mail inválido. **409**: identificador já usado (por empresa ou companhia) ou código IATA já usado.

### `GET /api/v1/plataforma/companhias-aereas`
- **200** `CompanhiaAereaResponse[]`, por nome.

## Administrador da companhia — `/api/v1/companhia/funcionarios`

Mesmo contrato de `/api/v1/motoristas` (HU23, HU26, HU27), com `funcionarios` no lugar de `motoristas` no corpo do lote:

| Método | Caminho | Resposta |
|---|---|---|
| `GET` | `/api/v1/companhia/funcionarios` | `FuncionarioResponse[]` `{ id, nome, login, ativo, criadoEm }` |
| `POST` | `/api/v1/companhia/funcionarios` | **201**; `{ nome, login, senha }` |
| `POST` | `/api/v1/companhia/funcionarios/lote` | **200**; `{ funcionarios: [{ nome, login, senha? }] }` → `{ criados, comErro, resultados[] }` |
| `PATCH` | `/api/v1/companhia/funcionarios/{id}` | **200**; `{ nome?, login?, ativo? }` |
| `PUT` | `/api/v1/companhia/funcionarios/{id}/senha` | **204**; `{ senha }` |

**404** para id que não seja funcionário da própria companhia.
