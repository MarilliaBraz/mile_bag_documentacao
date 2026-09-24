# Tasks: HU24 — Pedágio por praça na rota

- [x] T001 `V30__adicionar_localizacao_em_praca_pedagio.sql`; `PracaPedagio` com localização; `POST` aceita coordenadas, `PUT .../localizacao`; `PracaPedagioService.listarLocalizadas` e `buscarValorVigenteEm`
- [x] T002 `core/geo`: `Polyline6`, `GeometriaRota`, `PracaNaRota`; `RotaAlternativa.pracasPedagio`; `RoutingClient.calcularAlternativasComTracado` (`legs[].shape`, `directions_type: none`)
- [x] T003 `RotaService`: detecta as praças no traçado (alternativas e rota própria); `milebag.pedagio.raio-deteccao-metros` (150)
- [x] T004 `ViagemService`: trecho por praça com valor congelado; `AjusteViagemService`: pedágio original = soma × 2 se tudo valorado
- [x] T005 `FechamentoService`: valores do item em 2 casas
- [x] T006 Testes: `Polyline6Test`, `GeometriaRotaTest`, 2 em `RotaServiceTest`, 1 em `ViagemServiceTest`, 2 em `AjusteViagemServiceTest`, 1 em `FechamentoServiceTest`
- [x] T007 Front-end: localização no cadastro de praça e "Localização" por praça (`TelaPedagios`/`ValorPedagioForm`), praças e valores na escolha de rota (`MapaRotas`)
- [x] T008 Validação **contra API, PostgreSQL e Valhalla reais (mapa de Goiás)**: praça posicionada no início do trecho da BR-153 que o OSM marca como pedágio (Anápolis → Goiânia); a rota calculada pela API listou a praça nas duas alternativas que passam pela BR-153 e nenhuma na alternativa sem pedágio; a praça de teste em São Paulo não apareceu; o valor R$ 8,50 foi gravado no trajeto; após comprovante e fechamento o item ficou `CALCULADO` com **reembolso R$ 17,00 (2 × 8,50)** e status `COMPLETO` (antes: pendente). No navegador: cadastro com coordenadas (botão desabilitado com só uma), remover localização, e a praça com valor na escolha de rota do motorista (posição simulada). **A coordenada da praça de teste é o início do trecho pedagiado segundo o OSM, não uma praça levantada em campo.**
- [ ] T009 (pendente) Seletor de localização em mapa; confrontar praças reais de Goiás/divisas com o cadastro; várias praças parcialmente cadastradas no mesmo traçado
