# Feature Specification: HU34 — Registrar bagagem encontrada pela foto da etiqueta

**Feature Branch**: `feature/HU34-bagagem-com-etiqueta`

**Created**: 2026-10-28

**Status**: Especificada

**Origem**: sessão de trabalho de 2026-10-28 (série HU33–HU36). HU em `../../HUs/companhia-aerea/HU34-registrar-bagagem-com-etiqueta.md`. Requisitos: RF27, RD20, RI21.

## User Scenarios & Testing

### User Story 1 - Ler a etiqueta (Priority: P1)

1. **Given** o funcionário em "Registrar bagagem com etiqueta", **When** envia a foto, **Then** a API grava um `RASCUNHO` com a foto e devolve os campos lidos:
   - **código de barras** (ZXing, Interleaved 2 of 5 de 10 dígitos e Code 128, na foto e girada 90°) → número de 10 dígitos;
   - **texto** (Tesseract, como no BDO), se o código não foi lido e para os demais campos: número de 10 dígitos ou placa `LA 123456`, companhia (2 posições da placa), destino (código de 3 letras que exista na tabela de aeroportos), voo (`LA3456`, `G3 1234`), nome (`SOBRENOME/NOME`).
2. **Given** nada legível, **Then** o rascunho é criado do mesmo jeito, com os campos vazios e `origemLeitura = NENHUMA` — a conferência é manual (mesma regra do BDO, RN01).

### User Story 2 - Localização e aeroporto (Priority: P1)

1. **Given** uma foto com GPS nos metadados (EXIF), **Then** vale a posição da foto (`origemLocalizacao = FOTO`); senão, a do aparelho enviada junto (`APARELHO`); sem as duas, `NENHUMA`.
2. **Given** uma posição, **Then** o aeroporto sugerido é o mais próximo da tabela `aeroporto` (aeroportos brasileiros com IATA e voos regulares, base OurAirports, domínio público), com a distância em metros; acima de 50 km a sugestão vem marcada como distante e a tela pede confirmação do aeroporto.

### User Story 3 - Conferir e registrar (Priority: P1)

1. **Given** o rascunho, **When** o funcionário confirma com número da etiqueta (10 dígitos ou 2 posições + 6 dígitos) e aeroporto existente, **Then** a bagagem fica `REGISTRADA`, com autor e data e hora; os valores lidos ficam guardados junto dos conferidos.
2. **Given** número em outro formato ou aeroporto inexistente, **Then** **400**.
3. **Given** um rascunho, **When** o autor descarta, **Then** ele e a foto são apagados; **409** para registro já `REGISTRADA`; **404** para rascunho de outro funcionário.

### User Story 4 - Início do funcionário (Priority: P2)

1. **Given** o início, **Then** mostra "Registrar bagagem com etiqueta", os rascunhos do próprio funcionário e os 20 registros mais recentes da companhia (número, aeroporto, data, autor).

## Requirements

- **FR-001**: V41 — `aeroporto` (referência nacional, sem RLS: código IATA, nome, cidade, UF, coordenadas), com a carga dos 129 aeroportos.
- **FR-002**: V42 — `bagagem_encontrada` (RLS) conforme RD20.
- **FR-003**: domínio `business/bagagemencontrada`: `LeitorEtiqueta` (ZXing + Tesseract + `EtiquetaTextoParser`), `LocalizacaoFoto` (EXIF com `metadata-extractor`), `AeroportoService` (mais próximo por distância geodésica), `BagagemEncontradaService`, controller.
- **FR-004**: contrato em `contracts/bagagens-api.md`; `/api/v1/companhia/**` já é restrito aos perfis da companhia (HU33).
- **FR-005**: app — feature `companhia/bagagens` (início, captura, conferência), absorvendo o início da HU33.

## Assumptions

- A leitura é de melhor esforço; a conferência é obrigatória e é ela que vale.
- O código numérico da companhia dentro dos 10 dígitos não é convertido em código IATA (não há tabela livre confiável); a companhia vem da placa impressa, quando lida, ou da conferência.
- Fotos repassadas pelo WhatsApp perdem o EXIF; por isso a posição do aparelho é enviada sempre que o navegador permite.
