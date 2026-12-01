# Análise do Fluxograma ATIVMOB — Ciclo do Roteiro (Set/2026)

**Fontes analisadas:**
- `evidencias/imagens/ativmob-fluxograma-1. Ciclo do roteiro.drawio.png` — "ATIVMOB — ciclo do roteiro do motorista" (visão geral do ciclo).
- Print real da tela "Preencher" do ATIVMOB (o detalhe de página 2 citado no fluxograma), de uma entrega real. Retirado do repositório por conter dados pessoais do passageiro; a análise abaixo descreve o que ele mostrava.

**Confrontado com:** `HUs/motorista/` (HU01–HU08, HU17, HU18, HU19) e `requisitos/01-05` já existentes.

**Objetivo:** verificar se o MileBag (hoje só especificado, sem código ainda em `mile_bag_app/`) cobre todos os passos do ciclo do ATIVMOB — o app atual que o projeto pretende substituir (ver `evidencias/pesquisa-entregadores.md`, satisfação 3/5) — e identificar pontos de melhoria.

> **Atualização de 2026-11-16** (ver `sessao/2026-11-16.md`): o ATIVMOB é o aplicativo adaptado usado por **parte** do mercado, e **não atende a parte financeira**. As demais empresas de entrega não usam aplicativo algum e registram toda a operação pelo WhatsApp, com fotos e planilhas. Esta análise cobre só o primeiro cenário; para o segundo, o grupo "Monitoramentos" citado abaixo não é exceção, é a operação inteira.

---

## 1. Mapeamento passo a passo

| Passo do ATIVMOB | Cobertura no MileBag |
|---|---|
| Abrir ATIVMOB | Trivial — RI04 (PWA instalável) |
| **Aba Atividades** — banner "roteiro despachado" + contador de pendentes no rodapé | **Sem HU equivalente.** Ver §2 |
| **Selecionar atividade** — passageiro, endereço, BDO, bagagens, etiquetas, distância GPS | **Sem tela de detalhe própria.** Ver §3.1 |
| **Abrir rota** — seletor de app de mapas, navegação externa no Google Maps | RF03/RI03 calculam a rota **internamente** (Valhalla/OSRM), mas não há handoff para navegação turn-by-turn externa. Ver §3.2 |
| Tela Preencher (registrar status) — ver detalhe real em §3.4 | Corresponde a HU06/HU07, mas com granularidade maior: "Estou a caminho" e "Chegada no cliente" não têm estado equivalente em RD05 |
| Desfecho: sucesso → Produto entregue (canhoto + assinatura + recebedor) | HU06/RF06/RD06 — **cobre e supera**: também exige data, hora e coordenadas GPS no POD, que o fluxograma do ATIVMOB não mostra nesse passo |
| Desfecho: insucesso → Não concluída (cliente não encontrado, imprevisto, recusa) | HU07/RF07/RD07 — **cobre e supera**: catálogo configurável por tenant (RI10) vs. as 3 categorias fixas do ATIVMOB |
| Baixa da atividade — status carimbado, contador decrementa | RD05 (ciclo de vida) cobre o carimbo de data/hora; o contador decrementando na UI não tem RI equivalente |
| **Fora do sistema: reenvio de fotos por WhatsApp ao grupo "Monitoramentos"** | Não deve ser necessário no MileBag — RF14/RI05 (offline + autosync) atacam a causa raiz. Ver §3.3 |
| Restam atividades? → volta para Aba Atividades / Roteiro encerrado | **Sem conceito de "roteiro" com múltiplas atividades e loop.** Ver §2 |

---

## 2. Achado estrutural mais importante: falta o conceito de "roteiro" (multi-parada) — ✅ decidido em 2026-09-09

O fluxograma do ATIVMOB modela um **roteiro despachado** com **várias atividades** (paradas), e o motorista percorre cada uma em loop até "Restam atividades? → não → Roteiro encerrado". Há uma tela de lista (Aba Atividades) com banner de status do roteiro e contador de pendentes.

O MileBag, hoje, modela tudo em torno da **entrega individual**, autoatribuída uma a uma pelo motorista no momento da captura do BDO (RF02/HU02) — não existe em nenhum RD/RF/HU um conceito de "roteiro" que agrupe múltiplas entregas despachadas de uma vez, com lista/contador/banner. RF05 (bagagem carona) se aproxima — permite anexar uma bagagem extra a uma entrega já em andamento — mas é escopo mais restrito (mesma viagem, remuneração só da km complementar), não uma lista de paradas independentes.

Isso já havia sido sinalizado indiretamente em `analise-oportunidades.md` §2.3 ("visão consolidada das entregas do dia", citada por 66,7% dos entregadores), mas o fluxograma deixa mais explícito que no ATIVMOB isso não é só uma lista — é a **estrutura organizadora de todo o ciclo de trabalho do motorista** (dispatch → loop de paradas → encerramento).

**Decisão tomada em 2026-09-09:** a usuária/product owner optou por criar o conceito de painel/roteiro. Registrado como RF18, RD15, RI13 e `HUs/motorista/HU19-visualizar-painel-entregas-dia.md`. Para não conflitar com RN12 (que exclui "roteirização automática com otimização de múltiplas paradas"), o painel foi desenhado como uma **visão agregada** das entregas que o motorista já autoatribuiu a si mesmo uma a uma (RF02) — o sistema não decide nem otimiza a ordem de execução entre as paradas, apenas lista o que já está autoatribuído, com contador de pendentes e retorno automático à lista após cada baixa. Não é o modelo de dispatch pré-planejado do ATIVMOB (que despacha um roteiro pronto), mas resolve a mesma necessidade de visibilidade e navegação sequencial sem esbarrar na exclusão de escopo.

---

## 3. Pontos de melhoria adicionais identificados pelo fluxograma

### 3.1 Tela de detalhe da atividade selecionada
O ATIVMOB agrupa numa única tela: passageiro, endereço, dados do BDO, bagagens vinculadas, etiquetas e distância GPS, antes de abrir a rota. O MileBag tem os dados (RD02 BDO, RD03 bagagem carona) mas não há HU de uma tela de detalhe que reúna tudo isso num só lugar antes do motorista sair para a rota. Relacionado a §2 — se a decisão for criar a lista/painel de entregas do dia, essa tela de detalhe é o próximo nível de navegação natural.

**✅ Item "etiquetas" confirmado em 2026-09-09:** refere-se ao número de etiqueta de bagagem (tag number do padrão WorldTracer, formato IATA de 10 dígitos) — o identificador físico da mala, já coberto implicitamente pela extração genérica de RF01/OCR ("campos do padrão WorldTracer"), sem exigir requisito novo. É especialmente relevante quando há mais de uma bagagem na mesma entrega (RD03) — cada BDO/etiqueta identifica uma mala distinta. Adicionada nota explícita em RD02 (`requisitos/04-regras-dominio.md`) para deixar esse campo rastreável na documentação, já que RD02 já enumerava outros campos extraídos individualmente (telefone, e-mail).

### 3.2 Handoff para navegação externa — ✅ decidido em 2026-09-09
RF03/RI03 cobrem o **cálculo** da rota (distância, tempo, pedágio, alternativas) para fins de precificação. O ATIVMOB, por outro lado, delega a **navegação turn-by-turn** a um app externo (seletor "qual app de mapas?" → Google Maps). **Decisão:** o MileBag não abre app externo — a navegação (GPS/mapa) acontece dentro do próprio aplicativo do motorista (RF03/RI03 atualizados). Essa escolha também foi o que viabilizou tecnicamente a Alternativa 3 (checkpoints de GPS) do redesenho de RN02/RD04 — ver `requisitos/03-regras-negocio.md` (RN02, RN14) e `requisitos/04-regras-dominio.md` (RD04): como o app nunca perde o foreground para um app de navegação externo, os checkpoints de GPS registrados pelo próprio MileBag (partida, marcos RF19, comprovante RD06) são confiáveis sem depender de rastreamento contínuo em segundo plano — limitação real de PWA (RI04) que motivou a escolha do modelo híbrido em vez de trilha GPS 100% contínua.

### 3.3 Confirmação de sincronização por comprovante, não só indicador geral — ✅ decidido em 2026-09-09
O passo "Fora do sistema: reenvio das fotos por WhatsApp ao grupo Monitoramentos" é evidência de que, no ATIVMOB, o motorista não confia que o comprovante realmente chegou ao back-office — daí o reforço manual. RI05 já previa indicação de operação offline e pendência de sincronização, mas de forma geral. **Decisão:** reforçado RI05 e adicionado critério de aceite em HU08 — cada comprovante, ocorrência ou marco de progresso (RF19) agora deve ter um indicador de status individual ("sincronizado com sucesso" / "pendente" / "falhou"), não só um contador agregado — para que o motorista tenha certeza, item a item, de que não precisa de um canal paralelo.

### 3.4 Tela "Preencher" real (print retirado do repositório) — dois checkpoints intermediários que o fluxograma omitiu — ✅ decidido em 2026-09-09
O print mostra que a tela "Preencher" do ATIVMOB não pula direto de "chegou ao endereço" para o desfecho final. Ela lista, em sequência, **sete opções na mesma tela**:

1. **Estou a caminho** (ícone de relógio) — ping de que o motorista partiu em direção ao endereço.
2. **Chegada no cliente** (ícone de carrinho, exibido em cinza/inativo no print — sugere que só fica disponível depois de "Estou a caminho") — ping de chegada física ao local, antes de qualquer desfecho.
3. **Produto entregue** (verde) — mesmo desfecho de sucesso já mapeado em §1.
4. **Cliente não encontrado** / 5. **Imprevisto** / 6. **Cliente recusou o produto** (vermelho) — os três motivos de insucesso já mapeados em §1.
7. **Ligar para cliente** (verde, ícone de telefone) — ação de ligação direta, não um status.

O cabeçalho da tela também confirma quais dados ficam visíveis nesse passo: companhia aérea + base + número do BDO + sobrenome do passageiro, e o endereço completo de entrega — reforça o achado de §3.1 (tela de detalhe deve reunir esses campos).

**Gap 1 — checkpoints "a caminho" / "chegada no local" sem estado equivalente em RD05.** Hoje RD05 vai de "em execução" direto para "encerrada" (POD ou ocorrência) — não havia um estado intermediário que registrasse que o motorista está a caminho ou já chegou ao endereço. **Decisão:** adicionados como marcos opcionais em RD05, com RF19/RI14/HU20, e com notificação automática ao passageiro via RF17 — ataca diretamente o tipo de reclamação de horário não avisado achado em `reclame-aqui-pack-and-go.md`.

**Gap 2 — "Ligar para cliente" (chamada direta) não tem RF/RI equivalente.** RD02 já captura o telefone do passageiro e RF17/RD14/RI12/HU18 cobrem troca de mensagens assíncronas (WhatsApp/e-mail), mas não uma ligação telefônica direta a partir da tela da entrega. **Decisão:** adicionado RF20/RI15/HU21 — mesmo raciocínio de RN12 já usado para viabilizar RF17 se aplica aqui (não é "atendimento ao passageiro final" genérico, é comunicação motorista→passageiro sobre uma entrega específica).

---

## 4. Resumo

- **Confirmado que o MileBag cobre e, em pontos específicos, supera** os passos de POD (GPS+timestamp) e ocorrência (catálogo configurável) do ATIVMOB.
- **Decisões de produto tomadas em 2026-09-09 (todas as lacunas do fluxograma resolvidas):**
  1. Painel/roteiro (§2) — RF18, RD15, RI13, HU19. Resolve também a proposta já registrada em `analise-oportunidades.md` §2.3.
  2. Marcos de progresso "a caminho"/"chegada no endereço" (§3.4, gap 1) — RD05 (novo trecho), RF19, RI14, HU20, com notificação automática ao passageiro via RF17.
  3. Botão "Ligar para o passageiro" (§3.4, gap 2) — RF20, RI15, HU21.
  4. Sincronização granular por item (§3.3) — reforço em RI05 e critério de aceite adicional em HU08.
  5. Navegação sempre interna, sem app externo (§3.2) — RF03/RI03 atualizados.
- **Efeito colateral relevante da decisão 5:** ao decidir manter a navegação interna, a usuária pediu também a remoção do travamento de rota (RN02/RD04 original) — o motorista precisa poder recalcular a rota livremente por problemas reais na estrada, mas a empresa ainda precisa conferir a quilometragem real para o financeiro (motorista e tenant). Adotado o modelo híbrido (rota recalculável com histórico versionado + checkpoints de GPS nos momentos em que o app já está em uso — partida, marcos RF19, comprovante/ocorrência). Revisados: RN02, RD04 (renomeado de "Snapshot de rota" para "Trajeto da viagem"), RD05, RD13, RN13, RI03, RI11, HU03, HU04, e adicionada **RN14** (divergência significativa exige justificativa, sem bloquear a execução). Limiar de RN14 definido em seguida: **20% ou 3 km, o que for maior**, configurável por tenant (RF13/HU11). Detalhes em `requisitos/01, 03, 04, 05-*.md` e `sessao/2026-09-09.md`.

**✅ Specs regenerados em 2026-09-09:** `specs/HU03-calcular-e-escolher-rota/`, `specs/HU04-iniciar-viagem-rota-congelada/`, `specs/HU05-vincular-bagagem-carona/`, `specs/HU09-configurar-tabelas-tarifa/`, `specs/HU10-cadastrar-pracas-pedagio/`, `specs/HU12-gerar-fechamento-quinzenal/`, `specs/HU17-conferir-corrigir-relatorio-quinzenal/` e `specs/001-milebag-user-stories/` já refletem o modelo de trajeto reconstruído (HU03/HU04 com reescrita completa; os demais com edições pontuais de terminologia e das entidades referenciadas).

**✅ Item "etiquetas" confirmado em 2026-09-09** (§3.1) — número de etiqueta de bagagem (WorldTracer), já coberto por RF01/OCR; nota explícita adicionada em RD02.

Com isso, **todos os achados desta análise foram decididos e implementados na documentação.** Pendência final: gerar o ciclo spec-kit completo de HU19–HU21 (feito em 2026-09-09, ver `specs/HU19-visualizar-painel-entregas-dia/`, `specs/HU20-registrar-marcos-progresso-entrega/`, `specs/HU21-ligar-diretamente-passageiro/`).
