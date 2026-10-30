# Contrato de API: Consulta, ficha, exportação e busca nacional (HU36)

Complementa `../../HU34-bagagem-com-etiqueta/contracts/bagagens-api.md` e `../../HU35-bagagem-sem-etiqueta/contracts/bagagens-sem-etiqueta-api.md`. Perfis da companhia aérea (administrador e funcionário); outros perfis **403**.

## Filtros (consulta e CSV)

Todos opcionais, na query string:

| Parâmetro | Valores |
|---|---|
| `aeroporto` | código IATA de 3 letras |
| `de`, `ate` | `AAAA-MM-DD`, horário de Brasília, inclusivas; sobre `registradaEm` (ou `criadoEm` no rascunho) |
| `tipo` | `COM_ETIQUETA`, `SEM_ETIQUETA` |
| `tipoVolume` | os da HU35 |
| `cor` | as da HU35 |
| `situacao` | `REGISTRADA` (padrão), `RASCUNHO` |
| `texto` | até 60 caracteres; número da etiqueta, código SID ou nome do passageiro, sem diferenciar maiúsculas |

**400** valor fora das opções, data inválida, `de` depois de `ate` ou texto longo demais.

## `GET /api/v1/companhia/bagagens/consulta`

- Também `pagina` (a partir de 0) e `tamanho` (1 a 100, padrão 50).
- **200**:

```json
{ "itens": [ /* BagagemEncontradaResponse */ ], "total": 132, "pagina": 0, "tamanho": 50 }
```

## `GET /api/v1/companhia/bagagens/consulta.csv`

- **200** `text/csv; charset=UTF-8`, `Content-Disposition: attachment; filename="bagagens-encontradas-AAAA-MM-DD.csv"`. UTF-8 com BOM, separador `;`, até 5.000 linhas (as mais recentes).

## `GET /api/v1/companhia/bagagens/{id}/ficha`

- **200** `application/pdf`, `Content-Disposition: attachment; filename="ficha-<numero ou SID>.pdf"`. **409** rascunho. **404** de outra companhia.

## `GET /api/v1/companhia/busca-nacional?etiqueta=0957123456`

- **200**, mais recente primeiro:

```json
[
  {
    "companhia": { "nome": "Linhas Aéreas Exemplo", "codigoIata": "ZZ" },
    "aeroporto": { "codigo": "GRU", "nome": "Aeroporto Internacional de São Paulo/Guarulhos", "cidade": "Guarulhos", "uf": "SP" },
    "registradaEm": "2026-10-29T14:03:00Z",
    "latitude": -23.4356, "longitude": -46.4731,
    "daMinhaCompanhia": true,
    "id": "…"
  }
]
```

- `id` só vem quando `daMinhaCompanhia` é `true`; `latitude` e `longitude` só quando o registro tem localização.
- **400** número fora do formato (10 dígitos ou 2 posições da companhia e 6 dígitos).
