# Tasks: HU34 — Registrar bagagem encontrada pela foto da etiqueta

- [x] T001 `V41__aeroporto.sql` (tabela + carga) e `V42__bagagem_encontrada.sql`
- [x] T002 `LeitorTexto` em `core` (Tesseract do BDO); `LeitorEtiqueta` (ZXing + texto) e `EtiquetaTextoParser`
- [x] T003 `LocalizacaoFoto` (EXIF) e `AeroportoService` (mais próximo)
- [x] T004 `BagagemEncontradaService` e controllers
- [x] T005 Testes da API
- [x] T006 App: `companhia/bagagens` (início, captura, conferência), textos pt/es/en
- [x] T007 Validação na homologação: etiqueta com GPS na foto (GRU, 126 m; o EXIF vale mais que o celular), etiqueta de lado sem EXIF (GPS do celular, GYN), foto sem leitura vira rascunho e é descartada, 400 para número e aeroporto inválidos, 409 ao descartar registro confirmado, outra companhia recebe 404, empresa e motorista recebem 403. A etiqueta de lado revelou que o OCR lia a foto sem endireitar: corrigido na API.
- [ ] T008 (pendente) Validar com etiquetas reais e no celular
