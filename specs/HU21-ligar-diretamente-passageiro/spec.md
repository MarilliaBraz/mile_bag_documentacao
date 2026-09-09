# Feature Specification: HU21 — Ligar diretamente para o passageiro

**Feature Branch**: `HU21-ligar-diretamente-passageiro`

**Created**: 2026-09-09

**Status**: Draft

**Input**: HU de origem: `../../HUs/motorista/HU21-ligar-diretamente-passageiro.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF20), `../../requisitos/04-regras-dominio.md` (RD02), `../../requisitos/05-regras-interface.md` (RI15). Spec guarda-chuva: `../001-milebag-user-stories/spec.md` (fora da consolidação — ver `../../README.md`). Depende de HU01 (`../HU01-capturar-bdo-por-fotografia/`), origem do telefone do passageiro (RD02). Relacionada a HU18 (mensageria, `../../HUs/motorista/HU18-trocar-mensagens-passageiro.md`, ainda sem spec-kit) — RI15 pede que a ligação fique no mesmo local da conversa, mas as duas HUs são independentes uma da outra.

**Nota de origem**: definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`../../evidencias/analise-fluxograma-ativmob.md` §3.4), que mostra um botão "Ligar para cliente" no app atual.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ligar para o passageiro a partir da tela da entrega (Priority: P1)

Como motorista, eu quero ligar diretamente para o passageiro a partir da tela da entrega, para que eu resolva rapidamente uma dúvida ou imprevisto sem precisar sair do app para buscar o número em outro lugar.

**Why this priority**: Única User Story desta HU. É um recurso de baixo custo de implementação e já validado em campo pelo app concorrente (ATIVMOB).

**Independent Test**: Com uma entrega cujo BDO tem telefone do passageiro capturado, abrir a tela da entrega e confirmar que a opção de ligação está disponível e aciona a discagem do dispositivo.

**Acceptance Scenarios**:

1. **Given** que estou vendo uma entrega cujo BDO tem telefone do passageiro (RD02), **When** abro a tela dessa entrega, **Then** vejo uma opção de ligação direta.
2. **Given** que estou vendo essa opção, **When** toco nela, **Then** o dispositivo inicia a chamada telefônica para o número do passageiro, sem que eu precise digitar ou copiar o número.
3. **Given** que o BDO da entrega não tem telefone do passageiro capturado, **When** abro a tela dessa entrega, **Then** a opção de ligação não é exibida (não há número para ligar).

### Edge Cases

- O que acontece se o número de telefone capturado estiver incompleto ou malformado (ex.: menos dígitos que o esperado)? A opção de ligação continua visível — a validação de formato de telefone não é responsabilidade desta HU (é uma questão de qualidade de dados do BDO/OCR, já registrada como oportunidade em `../../evidencias/analise-oportunidades.md` §2.2); o dispositivo, não o app, é quem trata um número inválido ao tentar discar.
- O que acontece se o dispositivo do motorista não tiver capacidade de chamada telefônica (ex.: tablet sem chip)? Foge do controle do app — o sistema operacional do dispositivo é quem decide como tratar um link `tel:` sem app de telefone associado; não é tratado como erro pela aplicação.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST exibir, na tela da entrega, uma opção de ligação direta ao passageiro sempre que o BDO da entrega tiver telefone capturado (RD02).
- **FR-002**: O sistema MUST NOT exibir a opção de ligação quando o BDO não tiver telefone capturado.
- **FR-003**: O sistema MUST iniciar a chamada telefônica pelo próprio dispositivo ao acionar a opção, sem exigir que o motorista digite ou copie o número manualmente.
- **FR-004**: O sistema MUST posicionar essa opção no mesmo local onde a conversa por mensagens da entrega é exibida (RI15, HU18) — mesmo que HU18 ainda não esteja implementada, a posição reservada na interface é a mesma.

### Key Entities

Esta HU não introduz nenhuma entidade nova. Consome o campo de telefone já capturado no BDO (RD02, `../HU01-capturar-bdo-por-fotografia/data-model.md`).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O motorista consegue iniciar uma ligação ao passageiro em um único toque, a partir da tela da entrega, sem sair do app para buscar o número em outro lugar.
- **SC-002**: A opção de ligação nunca aparece para uma entrega sem telefone de passageiro capturado (FR-002), verificável em 100% dos casos.

## Assumptions

- Esta HU não registra nem audita o fato de uma ligação ter sido feita — não há requisito de log de chamadas (diferente das mensagens de HU18, que ficam registradas por RD14). Se isso vier a ser necessário (ex.: para conferência de atendimento), é uma extensão futura, fora do escopo definido aqui.
- A implementação técnica é um link `tel:` padrão do navegador/PWA — não há necessidade de uma API de telefonia própria nem de integração com serviço de terceiros.
- Esta HU é independente de HU18: pode ser implementada e entregue mesmo que HU18 (mensageria) ainda não exista, já que não depende de nenhum dado ou serviço definido por ela — apenas reserva o mesmo espaço de interface (RI15).
