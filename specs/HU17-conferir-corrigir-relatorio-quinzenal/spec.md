# Feature Specification: HU17 — Conferir e corrigir meu relatório quinzenal

**Feature Branch**: `HU17-conferir-corrigir-relatorio-quinzenal`

**Created**: 2026-08-21

**Status**: Draft

**Input**: HU-fonte `../../HUs/motorista/HU17-conferir-corrigir-relatorio-quinzenal.md`

**Fontes**: `../../HUs/motorista/HU17-conferir-corrigir-relatorio-quinzenal.md`, `../../requisitos/01-requisitos-funcionais.md` (RF16), `../../requisitos/03-regras-negocio.md` (RN13), `../../requisitos/04-regras-dominio.md` (RD13), `../../requisitos/05-regras-interface.md` (RI11). Ver também [`../001-milebag-user-stories/spec.md`](../001-milebag-user-stories/spec.md), User Story 2, e a HU consumidora [`../HU12-gerar-fechamento-quinzenal/spec.md`](../HU12-gerar-fechamento-quinzenal/spec.md) (HU12), que deve usar o valor ajustado (quando existir) no cálculo do fechamento.

**Nota sobre a origem**: diferente das demais 16 HUs, RN13/RF16/RD13/RI11 não constam no TAP original — foram definidas em sessão de trabalho de 2026-08-21, a pedido da administração/product owner, para resolver diretamente a divergência entre o valor apurado pela empresa e o esperado pelo motorista (problema citado na seção 1.2 do TAP).

**Regenerado em 2026-09-09**: HU04 deixou de "congelar" um snapshot único no início da viagem — agora consolida um "Trajeto" (histórico de cálculos de rota + checkpoints de GPS) no encerramento da entrega. O mecanismo de ajuste desta HU não muda: continua sendo um registro aditivo, feito na conferência do relatório quinzenal, distinto da justificativa de divergência de RN14 (exigida em campo, no momento do encerramento, quando o trajeto diverge muito da rota inicialmente sugerida). Onde este documento dizia "viagem congelada"/"valor originalmente congelado", leia-se "trajeto consolidado"/"valor final consolidado do trajeto".

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Conferir e corrigir meu relatório quinzenal antes do fechamento (Priority: P1)

O motorista visualiza e imprime um relatório com todas as suas entregas do período de fechamento em andamento, incluindo os valores usados no cálculo do pagamento de cada uma (quilometragem, tarifa aplicada, valor de pedágio). Para qualquer uma dessas entregas, o motorista pode corrigir diretamente um desses valores, desde que informe uma justificativa — a correção fica registrada como um ajuste, sem apagar o valor finalmente consolidado do trajeto, e passa a ser o valor usado quando o administrador do tenant gerar o fechamento do período.

**Why this priority**: É a resposta direta ao problema central do projeto (TAP, seção 1.2): a divergência recorrente entre o valor calculado pela empresa e o esperado pelo motorista, hoje insolúvel porque a quilometragem usada no pagamento não fica registrada de forma acessível ao motorista.

**Independent Test**: Pode ser testado com um motorista que já tem ao menos uma entrega encerrada com trajeto consolidado no período: acessar o relatório, tentar salvar uma correção sem justificativa (deve ser recusado), salvar uma correção com justificativa (deve ser aceito e refletido no relatório), e confirmar que um fechamento gerado depois usa o valor corrigido — tudo isso sem depender de nenhuma outra User Story além do que já existe em HU04, HU09, HU10 e HU12.

**Acceptance Scenarios**:

1. **Given** que tenho entregas com trajeto consolidado dentro do período de fechamento em andamento, **When** acesso meu relatório quinzenal, **Then** vejo a lista dessas entregas com os valores usados no cálculo (quilometragem, tarifa aplicada, valor de pedágio) e posso imprimir a página.
2. **Given** que estou vendo o relatório, **When** tento salvar uma correção em um dos valores calculados sem preencher a justificativa, **Then** o sistema recusa a operação e não salva nada.
3. **Given** que estou vendo o relatório, **When** corrijo um valor calculado e preencho a justificativa, **Then** o ajuste é salvo, atribuído a mim com data e hora, e o valor finalmente consolidado do trajeto continua visível e preservado.
4. **Given** que uma das minhas entregas tem um ajuste registrado, **When** o administrador do tenant gera o fechamento do período que contém essa entrega, **Then** o fechamento usa o valor ajustado (o mais recente), não o valor originalmente consolidado.
5. **Given** que já corrigi o mesmo campo de uma entrega mais de uma vez, **When** consulto o histórico daquela entrega, **Then** vejo todos os ajustes anteriores preservados, não apenas o mais recente.

### Edge Cases

- O que acontece se eu tentar corrigir uma entrega de outro motorista? O sistema recusa — só posso corrigir entregas atribuídas a mim.
- O que acontece se eu tentar corrigir uma entrega sem trajeto consolidado (sem valores finais calculados ainda)? O sistema recusa — não há o que corrigir antes de existir um trajeto encerrado (HU04).
- O que acontece se eu tentar corrigir uma entrega de um período cujo fechamento já foi gerado pelo administrador do tenant? O sistema permite o ajuste normalmente (RN13 não impõe prazo), mas o fechamento já emitido não é recalculado retroativamente — o efeito só aparece no próximo fechamento gerado (ver Assumptions).
- O que acontece se eu corrigir um valor e depois quiser voltar ao valor original? Registro um novo ajuste com o valor original e a justificativa da reversão — o histórico preserva os dois ajustes, não há operação de "desfazer" que apague o registro anterior.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST permitir que o motorista autenticado visualize suas próprias entregas com trajeto consolidado dentro de um período, com os valores atualmente vigentes usados no cálculo do pagamento (quilometragem de ida/volta, tarifa aplicada, valor de pedágio).
- **FR-002**: O sistema MUST apresentar esse relatório em formato pronto para impressão (RI11).
- **FR-003**: O sistema MUST permitir que o motorista registre uma correção (ajuste) em um dos três valores calculados de uma de suas próprias entregas: quilometragem, tarifa aplicada ou valor de pedágio.
- **FR-004**: O sistema MUST exigir uma justificativa não vazia para salvar qualquer ajuste, recusando a tentativa sem ela (RI11).
- **FR-005**: O sistema MUST preservar o valor finalmente consolidado do trajeto e o histórico completo de ajustes já registrados, nunca sobrescrevendo nenhum deles (RD13, RN02).
- **FR-006**: O sistema MUST usar o valor mais recente (o ajuste mais recente, se existir; senão o valor finalmente consolidado do trajeto) no cálculo de qualquer fechamento gerado após o ajuste (RN13, consumido por HU12).
- **FR-007**: O sistema MUST restringir o registro de ajustes às entregas atribuídas ao motorista autenticado — nunca a entregas de outro motorista.
- **FR-008**: O sistema MUST restringir o registro de ajustes a entregas que já têm um trajeto consolidado (HU04) — não há valor calculado a corrigir antes disso.
- **FR-009**: O sistema MUST registrar o autor (motorista) e a data/hora de cada ajuste.

### Key Entities

- **Ajuste de viagem**: registro de uma correção pontual em um dos valores finais calculados de um Trajeto já consolidado — campo corrigido, valor anterior, valor novo, justificativa, motorista autor, data/hora (RD13). Nunca substitui o registro do Trajeto original.
- **Trajeto**: já definido em [HU04](../HU04-iniciar-viagem-rota-congelada/data-model.md) — consultado, nunca modificado por esta HU.
- **Entrega**: já definida na spec-mãe — consultada para filtrar pelo motorista autenticado e pelo período.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Um motorista consegue visualizar e imprimir o relatório do período em andamento em poucos passos, sem depender de contato manual com a administração.
- **SC-002**: 100% dos ajustes salvos têm justificativa preenchida — nenhum ajuste sem justificativa chega a ser persistido.
- **SC-003**: Em nenhum momento um ajuste apaga ou sobrescreve o valor finalmente consolidado do trajeto — verificável nos testes automatizados de auditoria (alinhado ao princípio de auditabilidade de `mile_bag_audite/CONSTITUTION.md` §2).
- **SC-004**: Um fechamento gerado após um ajuste reflete o valor ajustado, verificável comparando o total do fechamento com o valor esperado pelo motorista.

## Assumptions

- Não há etapa de aprovação do administrador do tenant para um ajuste entrar em vigor — o motorista corrige diretamente (decisão confirmada em sessão de trabalho de 2026-08-21).
- Apenas os três valores citados (quilometragem, tarifa aplicada, valor de pedágio) são ajustáveis por esta HU; nenhum outro dado da entrega (endereço, nome do passageiro etc.) é editável aqui.
- Um motorista só pode ajustar entregas atribuídas a ele mesmo.
- Ajustes continuam permitidos mesmo depois de um fechamento do período já ter sido gerado; o fechamento já emitido não é recalculado retroativamente — o efeito só aparece no próximo fechamento gerado. Não foi solicitado nenhum mecanismo de bloqueio por prazo.
- O relatório é gerado sob demanda (não é uma entidade persistida) — mesmo padrão já adotado para o PDF de fechamento em [HU13](../HU13-emitir-relatorios-identidade-visual/spec.md).
