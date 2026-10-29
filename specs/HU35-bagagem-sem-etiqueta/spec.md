# Feature Specification: HU35 — Registrar bagagem encontrada sem etiqueta

**Feature Branch**: `feature/HU35-bagagem-sem-etiqueta`

**Created**: 2026-10-29

**Status**: Especificada

**Origem**: sessão de trabalho de 2026-10-28 (série HU33–HU36). HU em `../../HUs/companhia-aerea/HU35-registrar-bagagem-sem-etiqueta.md`. Requisitos: RF28, RD20, RD21, RI22.

## User Scenarios & Testing

### User Story 1 - Fotografar e sugerir a cor (Priority: P1)

1. **Given** o funcionário em "Registrar bagagem sem etiqueta", **When** envia a foto, **Then** a API grava um `RASCUNHO` do tipo `SEM_ETIQUETA` com a foto, a localização e o aeroporto sugerido (mesmas regras da HU34) e a **cor sugerida**: a cor nomeada mais frequente na região central da foto (onde a bagagem costuma estar), entre `PRETA`, `CINZA`, `BRANCA`, `BEGE`, `MARROM`, `VERMELHA`, `LARANJA`, `AMARELA`, `VERDE`, `AZUL`, `ROXA`, `ROSA`.
2. **Given** uma foto sem cor dominante clara (nenhuma cor com pelo menos 25% dos pixels), **Then** não há sugestão e o funcionário escolhe.

### User Story 2 - Descrever e registrar (Priority: P1)

1. **Given** o rascunho, **When** o funcionário envia tipo, tamanho, cor e aeroporto (e, opcionais, sinais, marca e observações), **Then** a bagagem fica `REGISTRADA` com autor, data e o código `SID-<aeroporto>-<ano>-<NNNNNN>` (RD21).
2. **Given** tipo, tamanho, cor ou sinal fora das opções, aeroporto inexistente, marca acima de 60 ou observações acima de 500 caracteres, **Then** **400**.
3. **Given** um rascunho `COM_ETIQUETA` na rota da descrição, ou `SEM_ETIQUETA` na confirmação da etiqueta, **Then** **409** (cada tipo tem a sua conferência).
4. **Given** já registrada, **Then** **409**; de outro funcionário, **404**. O descarte segue a HU34.

### User Story 3 - Etiqueta para imprimir (Priority: P1)

1. **Given** uma bagagem sem etiqueta registrada, **When** se pede o QR, **Then** a API devolve um PNG com o QR code do código SID; **404** para rascunho, para bagagem com etiqueta e para outra companhia.
2. **Given** a tela da etiqueta, **Then** mostra QR, código, aeroporto, data, tipo, tamanho e cor; "Imprimir" imprime só a etiqueta.

### User Story 4 - Início do funcionário (Priority: P2)

1. **Given** o início, **Then** há "Registrar bagagem sem etiqueta" ao lado do registro com etiqueta; nos recentes a bagagem sem etiqueta aparece pelo código SID com tipo e cor e abre a etiqueta; os rascunhos sem etiqueta voltam à descrição.

## Requirements

- **FR-001**: V43 — colunas da descrição em `bagagem_encontrada` (`lido_cor`, `cor`, `tipo_volume`, `tamanho`, `sinais`, `marca`, `observacoes`, `codigo_sid` único) e a sequência nacional `bagagem_sid_seq`; `CHECK` de que a sem etiqueta registrada tem tipo, tamanho, cor e código.
- **FR-002**: `CorPredominante` (só Java: reduz a foto, classifica cada pixel por matiz, saturação e brilho, conta na região central).
- **FR-003**: `BagagemEncontradaService.lerSemEtiqueta` e `registrarSemEtiqueta`; `GeradorSid`; QR com o ZXing já usado na HU34.
- **FR-004**: contrato em `contracts/bagagens-sem-etiqueta-api.md`.
- **FR-005**: app — captura e descrição em `companhia/bagagens`, etiqueta para imprimir, início com as duas ações.

## Assumptions

- A cor é uma sugestão de melhor esforço, como a leitura da etiqueta; a escolha do funcionário é o que vale. Fundo e chão ocupam as bordas da foto, por isso só a região central conta.
- Não há reconhecimento automático do tipo da bagagem: exigiria modelo de visão pago ou pesado para o servidor (RNF08); o formulário de toques cobre o caso em poucos segundos.
- A sequência do SID é nacional (não por aeroporto) para ser simples e nunca colidir entre companhias; o número não tem significado além de unicidade.
