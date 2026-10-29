# Feature Specification: HU36 — Consultar bagagens encontradas, ficha, exportação e busca nacional

**Feature Branch**: `feature/HU36-consulta-bagagens`

**Created**: 2026-10-29

**Status**: Especificada

**Origem**: sessão de trabalho de 2026-10-28 (série HU33–HU36, última). HU em `../../HUs/companhia-aerea/HU36-consultar-bagagens-encontradas.md`. Requisitos: RF29, RD22, RI23.

## User Scenarios & Testing

### User Story 1 - Consultar com filtros (Priority: P1)

1. **Given** o administrador ou um funcionário da companhia, **When** abre a consulta, **Then** vê as bagagens `REGISTRADA` da própria companhia, das mais recentes para as mais antigas, 50 por página, com o total encontrado.
2. **Given** os filtros `aeroporto`, `de` e `até` (datas no horário de Brasília, inclusivas), `tipo` (`COM_ETIQUETA`, `SEM_ETIQUETA`), `tipoVolume`, `cor`, `situacao` (`REGISTRADA`, padrão, ou `RASCUNHO`) e `texto`, **Then** a lista traz só o que atende a todos. O texto procura, sem diferenciar maiúsculas, no número da etiqueta, no código SID e no nome do passageiro.
3. **Given** um valor fora das opções, uma data inválida ou `de` depois de `até`, **Then** **400**.
4. **Given** outra companhia, **Then** nenhum registro da minha aparece (RLS).

### User Story 2 - Ficha na tela e em PDF (Priority: P1)

1. **Given** um registro da lista, **When** o abro, **Then** vejo a foto, os dados da etiqueta ou a descrição, o aeroporto, o mapa com o ponto, as coordenadas e de onde vieram, e quem registrou e quando.
2. **Given** uma bagagem `REGISTRADA`, **When** peço a ficha, **Then** a API devolve um PDF de uma página: companhia, título, foto, dados ou descrição (com o QR code do SID na sem etiqueta), aeroporto e distância, coordenadas e origem, um mapa de ruas com o ponto do registro e o crédito do OpenStreetMap, autor e data e hora (Brasília), e a data de emissão.
3. **Given** o servidor de mapas indisponível ou sem coordenadas, **Then** a ficha sai mesmo assim, sem o mapa e com o aviso correspondente.
4. **Given** um rascunho, **Then** **409**; de outra companhia, **404**.

### User Story 3 - Exportar CSV (Priority: P2)

1. **Given** os filtros da consulta, **When** peço "Exportar CSV", **Then** baixo `bagagens-encontradas-AAAA-MM-DD.csv` com todas as linhas que atendem aos filtros (até 5.000), em UTF-8 com BOM e separador `;` (abre direto no Excel em português): tipo, situação, número da etiqueta, código SID, companhia, destino, voo, passageiro, tipo de volume, tamanho, cor, sinais, marca, observações, aeroporto, distância, latitude, longitude, origem da localização, registrada em, criada em e registrado por.
2. **Given** um texto que começa com `=`, `+`, `-` ou `@`, **Then** a célula sai com um apóstrofo na frente (sem fórmula ao abrir a planilha).

### User Story 4 - Busca nacional (Priority: P1)

1. **Given** um número de etiqueta exato (10 dígitos ou placa de 2 posições e 6 dígitos, espaços ignorados), **When** busco, **Then** recebo cada bagagem com etiqueta registrada com aquele número em qualquer companhia: companhia (nome e IATA), aeroporto, data e hora e coordenadas, e se é da minha companhia (com o `id`, para abrir a ficha). Mais recente primeiro.
2. **Given** um número fora do formato, **Then** **400**; sem resultado, lista vazia.
3. **Given** um registro de outra companhia, **Then** não vem foto, passageiro, voo, destino, autor nem `id` (RD22); a ficha e o `GET /{id}` dela continuam **404**.
4. **Given** rascunhos e bagagens sem etiqueta, **Then** nunca aparecem na busca nacional.

## Requirements

- **FR-001**: V44 — tabela `bagagem_encontrada_nacional` sem RLS, só com os campos da RD22, mantida por trigger de `bagagem_encontrada` (como o `usuario_login` da V32) e preenchida com os registros existentes.
- **FR-002**: `GET /api/v1/companhia/bagagens/consulta` (paginada) e `GET /consulta.csv`, com `ConsultaBagagens` (filtros validados) e `Specification` do Spring Data.
- **FR-003**: `GET /api/v1/companhia/bagagens/{id}/ficha` (PDF, PDFBox já usado no fechamento) e `MapaEstatico` (mosaico de tiles do OpenStreetMap, com tempo limite e sem derrubar a ficha).
- **FR-004**: `GET /api/v1/companhia/busca-nacional?etiqueta=`.
- **FR-005**: contrato em `contracts/consulta-bagagens-api.md`.
- **FR-006**: app — consulta, ficha e busca nacional em `companhia/bagagens`, no menu do administrador e no início do funcionário.

## Assumptions

- O mapa da ficha usa os mesmos tiles do OpenStreetMap que o app já mostra (`MapaBase`), com o `User-Agent` do Milebag e o crédito exigido. São poucas fichas por dia, dentro da política de uso; o endereço dos tiles é configurável (`MILEBAG_TILES_URL`) para trocar por um servidor próprio.
- Os rascunhos aparecem na consulta para que o administrador veja fotos esquecidas sem conferir; a conferência continua sendo só do autor (HU34, HU35).
- A busca nacional não inclui o código SID: ela é por etiqueta, como no desenho aprovado. O SID já é único no país e pode entrar depois, se as companhias pedirem.
- A planilha sai em português, como as demais mensagens da API.
