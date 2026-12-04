# Contrato de API: Bagagens encontradas sem etiqueta (HU35)

Complementa `../../HU34-bagagem-com-etiqueta/contracts/bagagens-api.md`. Perfis da companhia aérea.

`BagagemEncontradaResponse` ganha:

```json
{
  "tipo": "SEM_ETIQUETA",
  "lido": { "origemLeitura": "NENHUMA", "cor": "VERMELHA" },
  "descricao": {
    "tipoVolume": "MALA_RIGIDA", "tamanho": "M", "cor": "VERMELHA",
    "sinais": ["FITA", "CADEADO"], "marca": "Samsonite", "observacoes": "Fita verde na alça",
    "pesoKg": 23.5, "codigoSid": "SID-GRU-2026-000123"
  },
  "qrUrl": "/api/v1/companhia/bagagens/{id}/qr"
}
```

`lido.cor` é a sugestão da foto (pode faltar); `descricao` e `qrUrl` só existem na sem etiqueta registrada.

Valores: `tipoVolume` `MALA_RIGIDA | MALA_TECIDO | MOCHILA | BOLSA | CAIXA | INSTRUMENTO | CARRINHO_BEBE | OUTRO`; `tamanho` `P | M | G`; `cor` `PRETA | CINZA | BRANCA | BEGE | MARROM | VERMELHA | LARANJA | AMARELA | VERDE | AZUL | ROXA | ROSA`; `sinais` `FITA | ADESIVO | CADEADO | AVARIA`; `pesoKg` opcional, em kg com uma casa decimal (omitido quando não informado).

## `POST /api/v1/companhia/bagagens/sem-etiqueta` (multipart)
- Partes: `foto`, `latitude?`, `longitude?`.
- **201** `RASCUNHO` `SEM_ETIQUETA` com `lido.cor`, `localizacao` e `aeroporto` sugerido. **400** imagem inválida.

## `PUT /api/v1/companhia/bagagens/{id}/descricao`
- **Request**: `{ tipoVolume, tamanho, cor, sinais?, marca?, observacoes?, pesoKg?, aeroportoCodigo }`. `pesoKg` é dado complementar (CBA, art. 234: a companhia registra o peso na nota de bagagem); é arredondado para uma casa decimal.
- **200** `REGISTRADA` com `descricao.codigoSid`. **400** valor fora das opções, aeroporto inexistente, marca > 60, observações > 500 ou `pesoKg` fora de 0,1 a 99,9. **409** já registrada ou bagagem com etiqueta. **404** de outro funcionário ou outra companhia.

## `PUT /api/v1/companhia/bagagens/{id}/confirmacao` (HU34)
- Passa a responder **409** para bagagem sem etiqueta.

## `GET /api/v1/companhia/bagagens/{id}/qr`
- **200** `image/png` com o QR do código SID. **404** sem código (rascunho ou com etiqueta) ou de outra companhia.
