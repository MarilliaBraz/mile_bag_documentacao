# Implementation Plan: HU35 — Registrar bagagem encontrada sem etiqueta

**Branch**: `feature/HU35-bagagem-sem-etiqueta` (mile_bag_api, mile_bag_app, mile_bag_documentacao), empilhada sobre a HU34 | **Spec**: `spec.md`

## API (`mile_bag_api`)

| Peça | O que faz |
|---|---|
| `V43__bagagem_sem_etiqueta.sql` | Colunas da descrição, `codigo_sid` único, `bagagem_sid_seq`, `CHECK` da sem etiqueta registrada |
| Enums | `CorBagagem`, `TipoVolume`, `TamanhoBagagem`, `SinalParticular` |
| `CorPredominante` | Cor sugerida pela foto (região central, pixels classificados por HSB) |
| `BagagemEncontrada` | `rascunhoSemEtiqueta`, `registrarDescricao` |
| `BagagemEncontradaService` | `lerSemEtiqueta`, `registrarSemEtiqueta` (gera o SID), `qrSid`; a confirmação da HU34 recusa a sem etiqueta |
| `BagagemEncontradaController` | `POST /sem-etiqueta`, `PUT /{id}/descricao`, `GET /{id}/qr` |

## App (`mile_bag_app`)

| Peça | O que faz |
|---|---|
| `TelaRegistrarSemEtiqueta` | Captura e descrição (tipo, tamanho, cor, sinais, marca, observações, aeroporto) |
| `TelaEtiquetaSid` | Etiqueta para imprimir (`@media print`) |
| `CampoAeroporto` | O seletor de aeroporto da HU34, compartilhado pelas duas conferências |
| `TelaInicioCompanhia` | As duas ações; recentes e rascunhos por tipo |
| Textos pt/es/en | Tipos, tamanhos, cores, sinais, etiqueta |

## Testes

- API: `CorPredominanteTest` (fotos sintéticas: mala no centro sobre fundo de outra cor, cinza neutro, sem dominante), `BagagemEncontradaServiceTest` (descrição e validações, SID, tipo trocado 409, QR só da registrada).
- Homologação: foto de uma mala vermelha sobre chão cinza com GPS no EXIF; descrição, SID e QR (lido de volta pelo ZXing); impressão; início; isolamento.
