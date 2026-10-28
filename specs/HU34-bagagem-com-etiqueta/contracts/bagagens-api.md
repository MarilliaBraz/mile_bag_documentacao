# Contrato de API: Bagagens encontradas (HU34)

Perfis da companhia aérea (`ADMINISTRADOR_COMPANHIA`, `FUNCIONARIO_COMPANHIA`).

`BagagemEncontradaResponse`:

```json
{
  "id": "…", "tipo": "COM_ETIQUETA", "situacao": "RASCUNHO | REGISTRADA",
  "lido": { "numeroEtiqueta": "0957123456", "companhia": "LA", "destino": "GRU", "voo": "LA3456", "nomePassageiro": "SILVA/MARIA", "origemLeitura": "CODIGO_BARRAS | TEXTO | NENHUMA" },
  "etiqueta": { "numeroEtiqueta": "…", "companhia": "…", "destino": "…", "voo": "…", "nomePassageiro": "…" },
  "localizacao": { "latitude": -23.43, "longitude": -46.47, "origem": "FOTO | APARELHO | NENHUMA" },
  "aeroporto": { "codigo": "GRU", "nome": "…", "cidade": "Guarulhos", "uf": "SP", "distanciaMetros": 850, "distante": false },
  "registradoPor": "Rita", "registradaEm": "…", "criadoEm": "…", "fotoUrl": "/api/v1/companhia/bagagens/{id}/foto"
}
```

`etiqueta` só existe depois da conferência; `localizacao` e `aeroporto` podem faltar.

## `POST /api/v1/companhia/bagagens` (multipart)
- Partes: `foto` (JPEG/PNG), `latitude?`, `longitude?` (posição do aparelho).
- **201** `RASCUNHO` com `lido`, `localizacao` e `aeroporto` sugerido. **400** formato de imagem inválido.

## `PUT /api/v1/companhia/bagagens/{id}/confirmacao`
- **Request**: `{ numeroEtiqueta, companhia?, destino?, voo?, nomePassageiro?, aeroportoCodigo }`.
- **200** `REGISTRADA`. **400** número fora do formato ou aeroporto inexistente. **409** já registrada. **404** de outro funcionário ou outra companhia.

## `DELETE /api/v1/companhia/bagagens/{id}`
- **204** rascunho do próprio funcionário apagado (com a foto). **409** já registrada. **404** de outro.

## `GET /api/v1/companhia/bagagens?situacao=RASCUNHO|REGISTRADA`
- `RASCUNHO`: os do próprio funcionário. `REGISTRADA`: os 20 mais recentes da companhia.

## `GET /api/v1/companhia/bagagens/{id}/foto`
- A imagem enviada.

## `GET /api/v1/aeroportos`
- **200** `[{ codigo, nome, cidade, uf }]`, por código — para a escolha manual.
