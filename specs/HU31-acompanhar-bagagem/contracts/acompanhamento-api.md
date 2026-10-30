# Contrato de API: Acompanhamento da entrega (HU31)

## `POST /api/v1/motorista/posicao` — motorista

- **Request**: `{ latitude, longitude, precisaoMetros? }` — coordenadas dentro dos limites do globo (**400** caso contrário).
- **200** `{ rastreando: true }`: a posição substituiu a anterior na tentativa em andamento do motorista.
- **200** `{ rastreando: false }`: o motorista não tem viagem em andamento; nada é gravado. O app para de enviar.

## `GET /api/v1/acompanhamento/{codigo}` — público (sem login)

**200** `AcompanhamentoResponse`:

```json
{
  "empresa": { "nome": "Transportes Alfa", "logotipoUrl": "/api/v1/acompanhamento/{codigo}/logotipo" },
  "bdoNumero": "GYNLA12342",
  "etapa": "VIAGEM_INICIADA | A_CAMINHO | CHEGADA | ENTREGUE | NAO_ENTREGUE",
  "iniciadaEm": "2026-10-28T13:05:00Z",
  "posicao": { "latitude": -16.68, "longitude": -49.26, "registradaEm": "2026-10-28T13:10:15Z" },
  "destino": { "latitude": -16.70, "longitude": -49.27 },
  "janelaReagendamento": { "inicio": "...", "fim": "..." }
}
```

- `posicao`: ausente antes da primeira leitura e **sempre** ausente com `etapa` `ENTREGUE` ou `NAO_ENTREGUE` (RN16).
- `destino`: o da rota escolhida para a tentativa (HU03), ausente se não houver.
- `logotipoUrl`: ausente quando o tenant não tem logotipo (HU13).
- `janelaReagendamento`: só com `NAO_ENTREGUE` de motivo de reagendamento (HU29).
- **404** `recurso-nao-encontrado`: código inexistente ou malformado.

## `GET /api/v1/acompanhamento/{codigo}/logotipo` — público

Imagem do logotipo do tenant dono do link; **404** sem logotipo ou com código inválido.
