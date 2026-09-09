# Feature Specification: HU02 — Autoatribuir a entrega

**Feature Branch**: `HU02-autoatribuir-entrega`

**Created**: 2026-08-20

**Regenerated**: 2026-09-09 — incorpora o recebimento automático do BDO por e-mail (RF21). Por ser um requisito puramente automático, sem interação direta de um usuário no momento do recebimento, RF21 não ganhou HU própria (mesmo padrão já usado no projeto para RF04, ver `../../HUs/README.md`); seu comportamento foi incorporado como critério de aceite desta HU, já que é aqui que o BDO recebido por e-mail se torna disponível para autoatribuição.

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU02-autoatribuir-entrega.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF02, RF21), `../../requisitos/03-regras-negocio.md` (RN01, não se aplica ao BDO por e-mail), `../../requisitos/04-regras-dominio.md` (RD02, RD05), `../../requisitos/05-regras-interface.md` (RI01, não se aplica ao BDO por e-mail). Spec guarda-chuva: `../001-milebag-user-stories/spec.md`. Depende de HU01 (`../HU01-capturar-bdo-por-fotografia/spec.md`, via de contingência) já concluída. Reaproveita a infraestrutura de e-mail self-hosted decidida em HU18 (`../HU18-trocar-mensagens-passageiro/research.md`, seção 2).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Autoatribuir a entrega a partir de um BDO disponível (Priority: P1)

Como motorista, eu quero atribuir a mim mesmo uma entrega a partir de um BDO disponível no sistema, seja um que acabei de fotografar ou um que já chegou automaticamente por e-mail, para que eu assuma a responsabilidade pela entrega sem depender de distribuição manual pelo back-office, e sem precisar fotografar um documento que a empresa já recebeu digitalmente.

**Why this priority**: Sem autoatribuição, um BDO capturado ou recebido fica órfão — nenhum motorista é responsável por ele e o fluxo de rota/viagem/comprovante não tem a quem atribuir. É o elo entre a entrada do BDO no sistema (HU01 ou o recebimento automático desta HU) e a execução da entrega (HU03 em diante). Também é o local onde o recebimento automático do BDO por e-mail (RF21) — a via principal de entrada, segundo o gargalo real identificado com a administração — se torna útil para o motorista.

**Independent Test**: Pode ser testada capturando um BDO (HU01) e verificando que, imediatamente após a confirmação, a opção de autoatribuição fica disponível e move a entrega para a lista do motorista; independentemente, pode ser testada simulando o recebimento de um e-mail de teste e verificando que o BDO resultante aparece disponível para autoatribuição sem nenhuma etapa de conferência.

**Acceptance Scenarios**:

1. **Given** que um BDO acabou de ser confirmado na tela de conferência (HU01), **When** o sistema apresenta a opção de autoatribuição, **Then** ela está disponível para o motorista sem etapas intermediárias.
2. **Given** que o motorista optou por autoatribuir a entrega, **When** a ação é confirmada, **Then** a entrega passa a constar na lista de entregas em andamento desse motorista.
3. **Given** que uma entrega já foi autoatribuída, **When** outro motorista tenta autoatribuí-la, **Then** o sistema impede a ação, pois a entrega já tem um responsável.
4. **Given** que chegou um e-mail na caixa de entrada dedicada do tenant com um telex do WorldTracer em formato reconhecível, **When** o sistema processa esse e-mail, **Then** um BDO é criado automaticamente com `origem = EMAIL_AUTOMATICO` e `statusConferencia = confirmado`, sem exigir fotografia nem tela de conferência, e fica disponível para autoatribuição.
5. **Given** que um BDO com `origem = EMAIL_AUTOMATICO` está disponível e ainda sem motorista responsável, **When** o motorista o seleciona na lista de BDOs disponíveis (HU19) e autoatribui, **Then** ele vê os mesmos dados que veria na tela de conferência de HU01 (passageiro, endereço, etiqueta de bagagem), mas sem precisar confirmar ou corrigir nada.
6. **Given** que um e-mail recebido não está no formato de telex WorldTracer esperado, **When** o sistema tenta processá-lo, **Then** nenhum BDO é criado a partir dele, e o e-mail é sinalizado para tratamento manual — o motorista continua podendo capturar esse BDO por fotografia (HU01, via de contingência).

### Edge Cases

- O que acontece se o motorista fechar o aplicativo antes de confirmar a autoatribuição? O BDO confirmado (por qualquer origem) permanece disponível para autoatribuição na próxima abertura do aplicativo, sem exigir nova captura.
- O que acontece se dois motoristas tentarem autoatribuir a mesma entrega quase simultaneamente (ex.: em cenário de reabertura de BDO)? Apenas o primeiro deve ter sucesso; o segundo recebe indicação de que a entrega já foi assumida.
- O que acontece se o mesmo BDO chegar tanto por e-mail quanto for fotografado por um motorista (ex.: o e-mail demorou e o motorista não esperou)? Ambos os registros existem como BDOs independentes; a checagem de duplicidade de HU01 (FR-007 daquela spec) é responsável por alertar o motorista nesse cenário antes da confirmação da fotografia — esta HU não deduplica automaticamente registros já confirmados.
- O que acontece se o parser do e-mail conseguir extrair apenas parte dos campos do telex? O BDO não é criado automaticamente — como não há tela de conferência para a via por e-mail, um registro parcial não pode ser corrigido depois; o e-mail é tratado como falha de reconhecimento (mesmo caminho do Edge Case de formato inesperado), e o motorista usa a via de contingência (HU01).
- O que acontece se a caixa de entrada de e-mail do tenant ainda não tiver sido provisionada? Nenhum BDO chega automaticamente para aquele tenant; a via de contingência (HU01) continua funcionando normalmente, sem depender do provisionamento do e-mail.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST oferecer, imediatamente após a confirmação de um BDO por fotografia, a opção de o motorista atribuir a si mesmo a entrega correspondente.
- **FR-002**: O sistema MUST registrar o motorista responsável ao confirmar a autoatribuição, sempre a partir do usuário autenticado (nunca de um parâmetro livre vindo do cliente).
- **FR-003**: O sistema MUST listar, para cada motorista, as entregas que ele autoatribuiu e que estão em andamento.
- **FR-004**: O sistema MUST impedir que uma entrega já atribuída a um motorista seja autoatribuída por outro.
- **FR-005**: O sistema MUST monitorar uma caixa de entrada de e-mail dedicada de cada tenant (endereço próprio, ex.: `bdo-{tenantId}@recebimento.<domínio-da-plataforma>`, na mesma infraestrutura self-hosted de HU18), extraindo os campos do BDO a partir do conteúdo de texto estruturado do telex do WorldTracer recebido.
- **FR-006**: O sistema MUST criar automaticamente um BDO com `origem = EMAIL_AUTOMATICO` e `statusConferencia = confirmado` quando o e-mail recebido for reconhecido com sucesso, sem exigir fotografia nem tela de conferência (RN01/RI01 não se aplicam a esta via).
- **FR-007**: O sistema MUST rejeitar a criação automática do BDO quando o e-mail recebido não estiver em formato reconhecível ou tiver campos obrigatórios ausentes, sinalizando o e-mail para tratamento manual em vez de criar um registro parcial.
- **FR-008**: O sistema MUST permitir a autoatribuição de um BDO com `origem = EMAIL_AUTOMATICO` do mesmo modo que um BDO com `origem = FOTO_MANUAL` (FR-001–FR-004 desta HU não distinguem origem).

### Key Entities

- **Entrega**: Liga um BDO confirmado (de qualquer origem) a um motorista responsável. Atributo relevante nesta HU: `motoristaResponsavel` (nulo até a autoatribuição).
- **BDO**: Entidade canônica definida em `../HU01-capturar-bdo-por-fotografia/data-model.md`; esta HU é responsável por um segundo caminho de criação (`origem = EMAIL_AUTOMATICO`, via FR-005/FR-006), além de consumir BDOs de ambas as origens na autoatribuição.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Todo BDO confirmado tem, no máximo, um motorista responsável a qualquer momento.
- **SC-002**: O motorista consegue autoatribuir uma entrega em uma única ação, sem navegação adicional além da tela de conferência do BDO (via fotografia) ou da lista de BDOs disponíveis (via e-mail, HU19).
- **SC-003**: Todo e-mail recebido na caixa de entrada do tenant em formato reconhecível de telex WorldTracer resulta em um BDO disponível para autoatribuição, sem intervenção manual.

## Assumptions

- A autoatribuição é a única forma de atribuição de entrega prevista nesta fase — não há distribuição manual pelo back-office no escopo desta HU.
- O e-mail recebido na caixa de entrada do tenant é o mesmo canal que a empresa já usa hoje fora do sistema (fora do escopo de RN12 — o sistema apenas automatiza a leitura desse canal já existente, sem integração eletrônica direta com a companhia aérea).
- O parser do e-mail reconhece o formato de texto estruturado do telex WorldTracer; variações de formato fora desse padrão caem no Edge Case de falha de reconhecimento, não em correção manual (não há tela de conferência nesta via).
