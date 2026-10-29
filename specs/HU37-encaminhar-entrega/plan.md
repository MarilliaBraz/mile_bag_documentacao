# Implementation Plan: HU37 — Encaminhar a bagagem encontrada para entrega

**Branch**: `feature/HU37-encaminhar-entrega` (mile_bag_api, mile_bag_app, mile_bag_documentacao), empilhada sobre a HU36 | **Spec**: `spec.md`

## API (`mile_bag_api`)

| Peça | O que faz |
|---|---|
| `V45__encaminhamento_entrega.sql` | `parceria_entrega` (companhia × empresa); origem `COMPANHIA_AEREA` no `bdo`; `encaminhamento_entrega` sem RLS com a etapa; triggers em `entrega` e `bagagem_carona` que mantêm a etapa |
| `ParceriaEntregaService` + controllers | Parceiras na plataforma (`GET`/`PUT`) e na companhia (`GET`) |
| `EncaminhamentoService` | Encaminhar e cancelar: grava na companhia, troca o tenant para a empresa para criar ou apagar o BDO (`saveAndFlush`) e volta |
| `BdoService.criarPorCompanhia` | O BDO confirmado com origem `COMPANHIA_AEREA`; publica o evento de BDO novo |
| `NotificadorBdoNovo` | Passa a receber o tenant no evento, para avisar os motoristas da empresa fora da requisição dela |
| `AvisoPassageiroEncaminhamento` | E-mail ao passageiro depois do commit |
| `BagagemEncontradaResponse.encaminhamento` | Etapa na ficha e na consulta; colunas novas no CSV |

## App (`mile_bag_app`)

| Peça | O que faz |
|---|---|
| `TelaCompanhias` | "Empresas parceiras" por companhia, numa gaveta com caixas de marcar |
| `TelaFichaBagagem` | "Encaminhar para entrega" (gaveta com o formulário), quadro "Entrega" com a etapa e "Cancelar encaminhamento" |
| `TelaConsultaBagagens` | Selo da etapa na lista |
| Motorista | O BDO de origem companhia aparece como os demais, com a companhia |
| Textos pt/es/en | Encaminhamento, etapas, parceiras |

## Testes

- API: `EncaminhamentoServiceTest` (validações, parceria, rascunho, duplicado, cancelar com e sem motorista), `ParceriaEntregaServiceTest`, teste do BDO criado e do evento; a etapa pelos triggers é conferida na homologação (o banco dos testes de unidade é simulado).
- Homologação: plataforma liga a ZZ a uma empresa; funcionário encaminha; motorista da empresa vê e assume o BDO; a etapa muda na ficha; viagem e comprovante levam a `ENTREGUE`; cancelamento antes e depois do motorista; outra companhia 404; empresa não parceira 400.
