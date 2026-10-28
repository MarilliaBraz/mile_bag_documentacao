# Implementation Plan: HU34 — Registrar bagagem encontrada pela foto da etiqueta

**Branch**: `feature/HU34-bagagem-com-etiqueta` (mile_bag_api, mile_bag_app, mile_bag_documentacao) | **Spec**: `spec.md`

## API (`mile_bag_api`)

| Peça | O que faz |
|---|---|
| `V41__aeroporto.sql` | Tabela de referência e carga (OurAirports, filtrada: Brasil, código IATA, voos regulares) |
| `V42__bagagem_encontrada.sql` | Registro com RLS (RD20) |
| Dependências | `com.google.zxing:core` + `javase` (Apache 2.0), `com.drewnoakes:metadata-extractor` (Apache 2.0) |
| `core/ocr/LeitorTexto` | O Tesseract do BDO extraído para `core`, reaproveitado aqui (CONVENTIONS §2.2) |
| `LeitorEtiqueta` | Código de barras (ZXing, com rotação) e, depois, texto; junta o que cada um achou |
| `EtiquetaTextoParser` | Regras de texto: 10 dígitos, placa, destino (só códigos da tabela), voo, nome |
| `LocalizacaoFoto` | GPS do EXIF |
| `AeroportoService` | Lista; mais próximo (distância geodésica, fórmula de haversine) |
| `BagagemEncontradaService` | Ler (rascunho), confirmar, descartar, listar |
| `BagagemEncontradaController`, `AeroportoController` | Contrato em `contracts/bagagens-api.md` |

## App (`mile_bag_app`)

| Peça | O que faz |
|---|---|
| `features/companhia/bagagens` | `TelaInicioCompanhia` (vinda de `companhia/inicio`), `TelaRegistrarEtiqueta` (captura + conferência), services, types |
| Textos pt/es/en | Captura, leitura, conferência, origem da localização, aeroporto |

## Testes

- API: `EtiquetaTextoParserTest`, `LeitorEtiquetaTest` (código de barras gerado pelo próprio ZXing, com e sem rotação), `AeroportoServiceTest` (mais próximo e distância), `BagagemEncontradaServiceTest` (localização da foto x aparelho, confirmação e validações, descarte só do autor e só rascunho).
- Homologação: foto de uma etiqueta gerada (código de barras + texto) com GPS no EXIF e outra sem; conferência; descarte; início com recentes e rascunhos; isolamento entre companhias.
