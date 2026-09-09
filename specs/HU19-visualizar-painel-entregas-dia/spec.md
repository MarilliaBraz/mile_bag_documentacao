# Feature Specification: HU19 — Visualizar o painel de entregas do dia

**Feature Branch**: `HU19-visualizar-painel-entregas-dia`

**Created**: 2026-09-09

**Regenerated**: 2026-09-09 — acrescenta a lista de BDOs disponíveis para autoatribuição (RF21). Sem essa lista, um BDO recebido automaticamente por e-mail (HU02) não teria como ser descoberto pelo motorista, já que não existe mais um "momento de captura" que o dispare automaticamente na tela do motorista.

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU19-visualizar-painel-entregas-dia.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF18, RF21), `../../requisitos/04-regras-dominio.md` (RD15), `../../requisitos/05-regras-interface.md` (RI13). Spec guarda-chuva: `../001-milebag-user-stories/spec.md` (fora da consolidação — ver `../../README.md`). Depende de HU02 (`../HU02-autoatribuir-entrega/spec.md`, que também implementa o recebimento automático por e-mail), HU04 (`../HU04-iniciar-viagem-rota-congelada/spec.md`), HU05 (`../HU05-vincular-bagagem-carona/spec.md`), HU06 (`../HU06-registrar-comprovante-entrega/`) e HU07 (`../HU07-registrar-ocorrencia-nao-entrega/`) já concluídas. HU20 (marcos de progresso, `../HU20-registrar-marcos-progresso-entrega/spec.md`) consome este painel para exibir o marco mais recente de cada entrega.

**Nota de origem**: definida em sessão de trabalho de 2026-09-09, a partir da comparação do ciclo de trabalho do motorista com o fluxograma do app atual (ATIVMOB) — ver `../../evidencias/analise-fluxograma-ativmob.md` §2. Resolve também a oportunidade já registrada em `../../evidencias/analise-oportunidades.md` §2.3 (visão consolidada das entregas do dia, citada por 66,7% dos entregadores pesquisados). Lista de BDOs disponíveis acrescentada na mesma sessão, quando RF21 foi definido.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver os BDOs disponíveis e navegar pelas entregas pendentes do dia (Priority: P1)

Como motorista, eu quero ver os BDOs disponíveis para eu atribuir a mim mesmo e todas as minhas entregas do dia ainda pendentes, numa única tela, com um contador de quantas restam, para que eu saiba o que já posso pegar para entregar e quanto trabalho falta, sem precisar fotografar um BDO que a empresa já recebeu digitalmente.

**Why this priority**: É a tela inicial do app do motorista — sem ela, o motorista não tem visibilidade do conjunto do próprio trabalho, nem descobre um BDO recebido automaticamente por e-mail (RF21) sem precisar fotografá-lo por engano. Única User Story desta HU.

**Independent Test**: Pode ser testado autoatribuindo (HU02) duas ou mais entregas a um motorista, e verificando que o painel lista todas, com o contador correto; encerrar uma delas (HU06) e verificar que ela desaparece da lista e o contador decrementa. Independentemente, pode ser testado criando um BDO de teste com `origem = EMAIL_AUTOMATICO` e verificando que ele aparece na lista de BDOs disponíveis, sem nenhuma ação do motorista além de abrir o app.

**Acceptance Scenarios**:

1. **Given** que tenho duas ou mais entregas autoatribuídas ainda não encerradas, **When** abro o app, **Then** vejo uma lista com todas elas e um contador mostrando quantas restam pendentes.
2. **Given** que estou vendo o painel, **When** toco em uma das entregas listadas, **Then** vejo o detalhe dela (passageiro, endereço, dados do BDO, bagagens carona vinculadas — HU05).
3. **Given** que estou vendo o detalhe de uma entrega, **When** registro o comprovante de entrega (HU06) ou uma ocorrência (HU07), **Then** volto automaticamente ao painel, que já não lista mais essa entrega e mostra o contador atualizado.
4. **Given** que tenho uma entrega com bagagem carona vinculada (HU05), **When** vejo o painel, **Then** a bagagem carona aparece dentro do detalhe da entrega principal, não como uma linha própria na lista.
5. **Given** que não tenho nenhuma entrega pendente, **When** abro o app, **Then** vejo o painel vazio com o contador em zero, sem erro.
6. **Given** que existem BDOs recebidos pelo sistema (por e-mail, RF21, ou fotografados por outro motorista que não chegou a autoatribuir) ainda sem motorista responsável, **When** abro o app, **Then** vejo uma segunda lista com todos eles, separada da lista de entregas já atribuídas a mim.
7. **Given** que estou vendo a lista de BDOs disponíveis, **When** toco em um deles para autoatribuir, **Then** ele some dessa lista e a entrega correspondente aparece na lista de entregas pendentes, com o contador atualizado.
8. **Given** que não existe nenhum BDO disponível, **When** abro o app, **Then** vejo a lista de BDOs disponíveis vazia, sem erro — a tela continua funcional a partir da lista de entregas pendentes.

### Edge Cases

- O que acontece se eu tiver uma entrega reaberta por ocorrência (HU07, `status = REABERTA`)? Ela continua aparecendo no painel como pendente — é uma tentativa em aberto, não uma entrega concluída.
- O que acontece se eu tiver uma entrega ainda `AGUARDANDO_ATRIBUICAO` (BDO confirmado, mas ainda sem motorista)? Não aparece na minha lista de entregas pendentes — o BDO correspondente aparece na lista de BDOs disponíveis (Acceptance Scenario 6), não na de entregas atribuídas.
- O que acontece se eu autoatribuir uma nova entrega enquanto já estou vendo o painel? Ela deve aparecer na lista e no contador na próxima vez que o painel for consultado (não é exigido push em tempo real nesta HU — ver Assumptions).
- O que acontece se eu estiver offline (HU08)? O painel deve continuar funcionando a partir dos dados já sincronizados localmente, incluindo entregas capturadas offline ainda não enviadas ao servidor. A lista de BDOs disponíveis reflete o último estado sincronizado — um BDO recebido por e-mail enquanto estou offline só aparece após a próxima sincronização.
- O que acontece se dois motoristas estiverem olhando a mesma lista de BDOs disponíveis e um deles autoatribuir um item? O outro motorista continua vendo o item até a próxima consulta ao painel (mesma limitação de FR-005/Assumptions, sem push em tempo real); a tentativa de autoatribuição do segundo motorista sobre um item já atribuído é rejeitada por HU02 (FR-004 daquela spec), não por esta HU.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST exibir, ao motorista autenticado, uma lista de todas as suas entregas autoatribuídas cujo `status` (RD05) não seja `ENCERRADA_COM_SUCESSO` — ou seja, `ATRIBUIDA`, `EM_ANDAMENTO` ou `REABERTA`.
- **FR-002**: O sistema MUST exibir um contador com a quantidade de entregas pendentes, atualizado a cada consulta ao painel.
- **FR-003**: O sistema MUST permitir abrir o detalhe de qualquer entrega listada, exibindo passageiro, endereço, dados do BDO e bagagens carona vinculadas (HU05).
- **FR-004**: O sistema MUST retornar automaticamente ao painel, com a lista e o contador atualizados, após o motorista encerrar uma entrega (comprovante — HU06 — ou ocorrência — HU07).
- **FR-005**: O sistema MUST NOT definir ou sugerir automaticamente uma ordem de execução entre as entregas listadas — a ordem exibida é a de autoatribuição (mais antiga primeiro), e o motorista decide livremente qual atender primeiro. Isso não constitui roteirização automática de múltiplas paradas (RN12 permanece intacta).
- **FR-006**: O sistema MUST funcionar em modo offline (HU08), a partir dos dados já sincronizados localmente no dispositivo.
- **FR-007**: O sistema MUST exibir, numa lista separada da lista de entregas pendentes (FR-001), todos os BDOs confirmados (de qualquer `origem` — RD02) que ainda não têm motorista responsável, ordenados por `dataCaptura`/`dataRecebimento` (mais antigo primeiro), sem otimizar ou sugerir automaticamente a ordem de atribuição (mesma restrição de FR-005/RN12).
- **FR-008**: O sistema MUST permitir autoatribuir, a partir dessa lista, qualquer BDO disponível com um toque, acionando o mesmo mecanismo de autoatribuição de HU02 — sem repetir a tela de conferência quando o BDO for `origem = EMAIL_AUTOMATICO`.
- **FR-009**: O sistema MUST remover um BDO da lista de disponíveis assim que ele for autoatribuído (por qualquer motorista), e adicionar a entrega correspondente à lista de entregas pendentes (FR-001) na consulta seguinte.

### Key Entities

Esta HU não introduz nenhuma entidade nova — é uma consulta agregada sobre entidades já existentes:
- **Entrega** (HU02): fonte do `status` usado para filtrar o que é "pendente" (FR-001).
- **BDO** (HU01/HU02): fonte da lista de BDOs disponíveis (FR-007) — filtrados por ainda não terem uma `Entrega` associada, de qualquer `origem`.
- **BagagemCarona** (HU05): exibida dentro do detalhe da entrega principal à qual está vinculada.
- **Trajeto** (HU04): consultado para saber se a entrega já está `EM_ANDAMENTO`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O motorista consegue ver todas as suas entregas pendentes do dia em uma única tela, sem precisar abrir cada entrega individualmente para saber quantas restam.
- **SC-002**: O contador de pendentes exibido corresponde exatamente ao número de entregas autoatribuídas ao motorista com `status` diferente de `ENCERRADA_COM_SUCESSO`, em 100% das consultas.
- **SC-003**: Depois de encerrar uma entrega, o motorista retorna ao painel sem nenhuma ação manual de navegação.
- **SC-004**: Todo BDO confirmado sem motorista responsável aparece na lista de disponíveis na consulta seguinte à sua criação, independentemente da origem (fotografia ou e-mail automático).

## Assumptions

- O painel é consultado sob demanda (ao abrir o app ou ao retornar de uma baixa) — não há exigência de atualização em tempo real/push quando outro processo (ex.: back-office, ou o recebimento automático de e-mail) altera o status de uma entrega ou cria um BDO enquanto o painel está aberto.
- "Entregas do dia" no nome da HU é uma forma de falar — o filtro real é por `status` pendente (FR-001), não por uma janela de tempo (data de captura). Uma entrega pendente de um dia anterior continua aparecendo até ser encerrada; não há expiração automática. O mesmo vale para a lista de BDOs disponíveis (FR-007).
- A ordenação por data de autoatribuição (mais antiga primeiro) é a mais simples e suficiente para esta HU; se pesquisas futuras indicarem necessidade de reordenação manual pelo motorista, isso pode ser revisitado (fora do escopo desta HU).
