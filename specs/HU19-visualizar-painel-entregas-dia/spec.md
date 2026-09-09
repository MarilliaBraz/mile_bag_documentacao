# Feature Specification: HU19 — Visualizar o painel de entregas do dia

**Feature Branch**: `HU19-visualizar-painel-entregas-dia`

**Created**: 2026-09-09

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU19-visualizar-painel-entregas-dia.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF18), `../../requisitos/04-regras-dominio.md` (RD15), `../../requisitos/05-regras-interface.md` (RI13). Spec guarda-chuva: `../001-milebag-user-stories/spec.md` (fora da consolidação — ver `../../README.md`). Depende de HU02 (`../HU02-autoatribuir-entrega/spec.md`), HU04 (`../HU04-iniciar-viagem-rota-congelada/spec.md`), HU05 (`../HU05-vincular-bagagem-carona/spec.md`), HU06 (`../HU06-registrar-comprovante-entrega/`) e HU07 (`../HU07-registrar-ocorrencia-nao-entrega/`) já concluídas. HU20 (marcos de progresso, `../HU20-registrar-marcos-progresso-entrega/spec.md`) consome este painel para exibir o marco mais recente de cada entrega.

**Nota de origem**: definida em sessão de trabalho de 2026-09-09, a partir da comparação do ciclo de trabalho do motorista com o fluxograma do app atual (ATIVMOB) — ver `../../evidencias/analise-fluxograma-ativmob.md` §2. Resolve também a oportunidade já registrada em `../../evidencias/analise-oportunidades.md` §2.3 (visão consolidada das entregas do dia, citada por 66,7% dos entregadores pesquisados).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver e navegar pelas entregas pendentes do dia (Priority: P1)

Como motorista, eu quero ver todas as minhas entregas do dia ainda pendentes numa única lista, com um contador de quantas restam, para que eu saiba quanto trabalho falta e possa navegar entre elas sem perder o contexto.

**Why this priority**: É a tela inicial do app do motorista — sem ela, o motorista não tem visibilidade do conjunto do próprio trabalho, precisando lembrar de cada entrega individualmente. Única User Story desta HU.

**Independent Test**: Pode ser testado autoatribuindo (HU02) duas ou mais entregas a um motorista, e verificando que o painel lista todas, com o contador correto; encerrar uma delas (HU06) e verificar que ela desaparece da lista e o contador decrementa.

**Acceptance Scenarios**:

1. **Given** que tenho duas ou mais entregas autoatribuídas ainda não encerradas, **When** abro o app, **Then** vejo uma lista com todas elas e um contador mostrando quantas restam pendentes.
2. **Given** que estou vendo o painel, **When** toco em uma das entregas listadas, **Then** vejo o detalhe dela (passageiro, endereço, dados do BDO, bagagens carona vinculadas — HU05).
3. **Given** que estou vendo o detalhe de uma entrega, **When** registro o comprovante de entrega (HU06) ou uma ocorrência (HU07), **Then** volto automaticamente ao painel, que já não lista mais essa entrega e mostra o contador atualizado.
4. **Given** que tenho uma entrega com bagagem carona vinculada (HU05), **When** vejo o painel, **Then** a bagagem carona aparece dentro do detalhe da entrega principal, não como uma linha própria na lista.
5. **Given** que não tenho nenhuma entrega pendente, **When** abro o app, **Then** vejo o painel vazio com o contador em zero, sem erro.

### Edge Cases

- O que acontece se eu tiver uma entrega reaberta por ocorrência (HU07, `status = REABERTA`)? Ela continua aparecendo no painel como pendente — é uma tentativa em aberto, não uma entrega concluída.
- O que acontece se eu tiver uma entrega ainda `AGUARDANDO_ATRIBUICAO` (BDO confirmado, mas ainda sem motorista)? Não aparece no meu painel — só entregas já autoatribuídas a mim entram na lista (RF18).
- O que acontece se eu autoatribuir uma nova entrega enquanto já estou vendo o painel? Ela deve aparecer na lista e no contador na próxima vez que o painel for consultado (não é exigido push em tempo real nesta HU — ver Assumptions).
- O que acontece se eu estiver offline (HU08)? O painel deve continuar funcionando a partir dos dados já sincronizados localmente, incluindo entregas capturadas offline ainda não enviadas ao servidor.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST exibir, ao motorista autenticado, uma lista de todas as suas entregas autoatribuídas cujo `status` (RD05) não seja `ENCERRADA_COM_SUCESSO` — ou seja, `ATRIBUIDA`, `EM_ANDAMENTO` ou `REABERTA`.
- **FR-002**: O sistema MUST exibir um contador com a quantidade de entregas pendentes, atualizado a cada consulta ao painel.
- **FR-003**: O sistema MUST permitir abrir o detalhe de qualquer entrega listada, exibindo passageiro, endereço, dados do BDO e bagagens carona vinculadas (HU05).
- **FR-004**: O sistema MUST retornar automaticamente ao painel, com a lista e o contador atualizados, após o motorista encerrar uma entrega (comprovante — HU06 — ou ocorrência — HU07).
- **FR-005**: O sistema MUST NOT definir ou sugerir automaticamente uma ordem de execução entre as entregas listadas — a ordem exibida é a de autoatribuição (mais antiga primeiro), e o motorista decide livremente qual atender primeiro. Isso não constitui roteirização automática de múltiplas paradas (RN12 permanece intacta).
- **FR-006**: O sistema MUST funcionar em modo offline (HU08), a partir dos dados já sincronizados localmente no dispositivo.

### Key Entities

Esta HU não introduz nenhuma entidade nova — é uma consulta agregada sobre entidades já existentes:
- **Entrega** (HU02): fonte do `status` usado para filtrar o que é "pendente" (FR-001).
- **BagagemCarona** (HU05): exibida dentro do detalhe da entrega principal à qual está vinculada.
- **Trajeto** (HU04): consultado para saber se a entrega já está `EM_ANDAMENTO`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O motorista consegue ver todas as suas entregas pendentes do dia em uma única tela, sem precisar abrir cada entrega individualmente para saber quantas restam.
- **SC-002**: O contador de pendentes exibido corresponde exatamente ao número de entregas autoatribuídas ao motorista com `status` diferente de `ENCERRADA_COM_SUCESSO`, em 100% das consultas.
- **SC-003**: Depois de encerrar uma entrega, o motorista retorna ao painel sem nenhuma ação manual de navegação.

## Assumptions

- O painel é consultado sob demanda (ao abrir o app ou ao retornar de uma baixa) — não há exigência de atualização em tempo real/push quando outro processo (ex.: back-office) altera o status de uma entrega enquanto o painel está aberto.
- "Entregas do dia" no nome da HU é uma forma de falar — o filtro real é por `status` pendente (FR-001), não por uma janela de tempo (data de captura). Uma entrega pendente de um dia anterior continua aparecendo até ser encerrada; não há expiração automática.
- A ordenação por data de autoatribuição (mais antiga primeiro) é a mais simples e suficiente para esta HU; se pesquisas futuras indicarem necessidade de reordenação manual pelo motorista, isso pode ser revisitado (fora do escopo desta HU).
