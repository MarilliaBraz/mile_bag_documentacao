# Fase 0 — Pesquisa e Decisões Técnicas: HU19

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

## 1. Endpoint dedicado vs. reaproveitar `GET /api/v1/entregas` de HU02

**Decision**: Criar um endpoint dedicado `GET /api/v1/motorista/painel-entregas`, específico para o formato consumido pela tela do painel (contador + lista com dados resumidos + bagagens carona), em vez de reaproveitar diretamente `GET /api/v1/entregas?motorista=me&status=...` (contrato de HU02, `../HU02-autoatribuir-entrega/contracts/entrega-api.md`).

**Rationale**: O endpoint de HU02 foi desenhado para filtrar por um único valor de `status` e retornar "dados resumidos do BDO associado" — não cobre o contador agregado nem a lista de bagagens carona vinculadas, e exigiria três chamadas com `status` diferentes (`ATRIBUIDA`, `EM_ANDAMENTO`, `REABERTA`) para compor o painel. Um endpoint próprio, alinhado 1:1 ao que a tela precisa, evita esse custo de composição no cliente e mantém HU02 livre para evoluir seu próprio caso de uso original (não o do painel).

**Alternatives considered**: Generalizar o endpoint de HU02 para aceitar múltiplos valores de `status` e incluir bagagens carona na resposta — descartado por acoplar a evolução de HU02 a uma necessidade que é específica desta HU; motivo semelhante ao que já levou outras HUs deste projeto a preferir endpoints próprios quando o formato de resposta diverge (ver, por exemplo, a separação entre `GET /api/v1/motorista/relatorio-quinzenal`, de HU17, e `GET /api/v1/entregas`, de HU02).

## 2. Sem paginação nesta versão

**Decision**: O endpoint do painel retorna a lista completa de entregas pendentes do motorista, sem paginação.

**Rationale**: O volume esperado de entregas pendentes simultâneas por motorista é baixo (poucas dezenas, no máximo, dado o ciclo de captura → atribuição → execução → encerramento de cada uma) — não há indício, nas evidências de campo (`../../evidencias/pesquisa-entregadores.md`), de motoristas com backlogs grandes. Paginação seria complexidade não solicitada (princípio de simplicidade).

**Alternatives considered**: Paginação por cursor, como usada em listagens administrativas maiores (ex.: HU12/fechamento) — descartada por falta de evidência de necessidade; pode ser revisitada se o uso real revelar volumes maiores.

## 3. Endpoint separado para BDOs disponíveis, não uma terceira lista dentro do mesmo endpoint

**Decision**: `GET /api/v1/motorista/bdos-disponiveis` é um endpoint próprio, distinto de `GET /api/v1/motorista/painel-entregas`, mesmo os dois sendo consumidos pela mesma tela.

**Rationale**: os dois recursos têm fontes de dados e regras de filtro completamente diferentes (`Entrega` do motorista autenticado vs. `BDO` sem `Entrega` de todo o tenant) — combiná-los num único endpoint misturaria duas consultas independentes em uma resposta artificialmente acoplada, só porque a tela as exibe lado a lado. Mesmo raciocínio já usado na decisão 1 desta HU (endpoint dedicado, alinhado 1:1 à necessidade, em vez de generalizar um existente).

**Alternatives considered**: Um único endpoint `GET /api/v1/motorista/painel` retornando `{ bdosDisponiveis, entregasPendentes, contadorPendentes }` — descartado pelo motivo acima; também tornaria mais difícil o cache/invalidação independente de cada lista no front-end (autoatribuir um item da lista de disponíveis não deveria exigir reconsultar entregas, e vice-versa).

## 4. Sem atualização em tempo real (push)

**Decision**: O painel é consultado sob demanda (ver Assumptions do `spec.md`), sem WebSocket ou polling automático.

**Rationale**: Consistente com a decisão já tomada no research-mãe (`../001-milebag-user-stories/research.md`, seção 6) de que o app do motorista não depende de conexão em tempo real — o padrão do projeto é fila local + sincronização ao reconectar (HU08), não push. Introduzir tempo real só para este painel seria inconsistente com o resto da aplicação.

**Alternatives considered**: Nenhuma — decorre diretamente da arquitetura offline-first já estabelecida.
