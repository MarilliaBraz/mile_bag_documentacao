# Implementation Plan: HU36 — Consultar bagagens encontradas, ficha, exportação e busca nacional

**Branch**: `feature/HU36-consulta-bagagens` (mile_bag_api, mile_bag_app, mile_bag_documentacao), empilhada sobre a HU35 | **Spec**: `spec.md`

## API (`mile_bag_api`)

| Peça | O que faz |
|---|---|
| `V44__bagagem_encontrada_nacional.sql` | Tabela sem RLS com número, companhia, aeroporto, data e coordenadas; trigger que a mantém; carga dos registros existentes |
| `BagagemEncontradaNacional` + repositório | Entidade só de leitura (`@Immutable`), como `UsuarioLogin` |
| `ConsultaBagagens` | Os filtros validados (opções, datas, texto) e a `Specification` |
| `BagagemEncontradaService` | `consultar` (página), `exportarCsv`, `ficha` |
| `PlanilhaBagagens` | Linhas do CSV (`;`, BOM, aspas, proteção contra fórmulas) |
| `FichaBagagemPdf` | A ficha em PDFBox: foto, dados, QR, mapa, autoria |
| `core/geo/MapaEstatico` + `TilesProperties` | Mosaico de tiles com o ponto marcado; vazio se o servidor falhar |
| `core/pdf/TextoPdf` | O filtro de caracteres das fontes padrão, que era privado do relatório do fechamento |
| `BuscaNacionalService` + controller | `GET /api/v1/companhia/busca-nacional` |

## App (`mile_bag_app`)

| Peça | O que faz |
|---|---|
| `TelaConsultaBagagens` | Filtros, lista paginada, exportar CSV |
| `TelaFichaBagagem` | A ficha na tela, com mapa (`MapaBase`) e "Baixar ficha (PDF)" |
| `TelaBuscaNacional` | Número da etiqueta, resultados com mapa |
| `App.tsx` e menu | A área `/companhia` passa a aceitar o funcionário; menu por perfil |
| `TelaInicioCompanhia` | Atalhos para a consulta e a busca nacional; recentes abrem a ficha |
| Textos pt/es/en | Filtros, ficha, busca nacional |

## Testes

- API: `ConsultaBagagensTest` (filtros e validações), `PlanilhaBagagensTest` (BOM, aspas, fórmulas), `MapaEstaticoTest` (conta dos tiles, servidor fora), `FichaBagagemPdfTest` (com e sem etiqueta, sem mapa; texto extraído do PDF), `BagagemEncontradaServiceTest` (ficha de rascunho 409), `BuscaNacionalServiceTest` (formato, outra companhia sem `id`).
- Homologação: consulta com filtros, CSV aberto e conferido, ficha PDF com mapa, busca nacional com o mesmo número registrado em duas companhias, isolamento (404 da ficha de outra companhia), motorista 403.
