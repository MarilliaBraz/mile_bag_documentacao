# Fase 0 — Pesquisa e Decisões Técnicas: HU03

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

A decisão de motor de rotas/geocodificação (Valhalla ou OSRM; Nominatim ou Photon) já está registrada em [`../001-milebag-user-stories/research.md`](../001-milebag-user-stories/research.md), seção 5, incluindo a recomendação de Valhalla como default por suportar melhor múltiplas rotas alternativas — requisito direto de FR-002 desta HU.

**Ponto específico desta HU**: geocodificação de endereço com falha (Edge Case do spec) exige que a interface permita reposicionar manualmente o pino do endereço de entrega no mapa antes de recalcular a rota — comportamento de UI a implementar na feature `motorista/rota`, sem impacto na escolha do motor de rotas.

**Decisão de 2026-09-09 — navegação interna, sem handoff externo**: avaliada e descartada a opção de abrir um app de mapas externo (Google Maps/Waze) para a navegação turn-by-turn, como faz o app concorrente ATIVMOB (`../../evidencias/analise-fluxograma-ativmob.md` §3.2). Motivo: manter a navegação sempre dentro do próprio app é o que permite ao HU04 confiar nos cálculos desta HU (mais os checkpoints de GPS pontuais) como fonte do trajeto real, sem depender de rastreamento de GPS em segundo plano — que é pouco confiável em PWA (RI04) e se perde justamente quando o app perde o foco para um app externo. Essa decisão também é o motivo pelo qual esta HU passou a permitir recálculo a qualquer momento da execução (FR-007): sem app externo, o próprio HU03 é o único caminho para o motorista se adaptar a um desvio.
