# Fase 0 — Pesquisa e Decisões Técnicas: HU17

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

Não há decisão de stack nova além do que já está em [`../001-milebag-user-stories/research.md`](../001-milebag-user-stories/research.md). Três pontos específicos desta HU precisavam de decisão:

## 1. Ajuste direto pelo motorista, sem aprovação do administrador

**Decision**: O motorista corrige o valor diretamente; não existe etapa de aprovação do administrador do tenant antes do ajuste entrar em vigor.

**Rationale**: Decisão confirmada explicitamente pela administração/product owner na sessão de trabalho que originou esta HU (2026-08-21), ao ser perguntada diretamente sobre as duas alternativas. Mantém a simplicidade do fluxo (RN13) sem introduzir uma fila de aprovação não solicitada.

**Alternatives considered**: Motorista solicita e administrador aprova — descartada explicitamente pela mesma decisão. Fica registrada aqui como a alternativa mais alinhada aos princípios de confiabilidade/auditabilidade caso o comportamento precise ser revisto no futuro (ex.: se ajustes começarem a ser usados de forma abusiva).

## 2. Um registro de ajuste por correção, não um "editar em lugar"

**Decision**: Cada correção gera um novo registro `AjusteViagem` (campo, valor anterior, valor novo, justificativa, autor, data). Não existe operação de UPDATE sobre um ajuste já salvo, nem sobre os campos finais consolidados do `Trajeto`.

**Rationale**: É a única forma de cumprir FR-005/RD13 (histórico completo preservado) e o princípio de auditabilidade — um valor "corrigido de novo" produz um novo registro, não some o rastro do anterior. Consistente com o padrão já usado no projeto para os registros do trajeto em si (RN02, regenerada 2026-09-09): nenhum registro do histórico é sobrescrito, só complementado — seja o `CalculoRota`/`CheckpointGps` append-only de HU04, seja o `AjusteViagem` desta HU.

**Alternatives considered**: Um único registro de "valor vigente" por (viagem, campo), atualizado a cada correção — descartado por apagar o histórico de correções anteriores, contrariando FR-005 e o Acceptance Scenario 5 do spec.

## 3. Impressão do relatório do motorista: CSS de impressão no front-end, sem PDF no servidor

**Decision**: O relatório é renderizado como página HTML normal no `mile_bag_app`, com uma folha de estilo `@media print` dedicada (esconde navegação, ajusta layout para papel), usando a função de impressão do próprio navegador. Não é gerado PDF no servidor para este relatório.

**Rationale**: Diferente do relatório de fechamento (HU12/HU13), que é um documento formal remetido à companhia aérea e por isso precisa de identidade visual do tenant e de um formato estável (PDF gerado no servidor), este relatório é uma conferência pessoal do motorista — não há requisito de identidade visual nem de reprodutibilidade exata fora do momento da consulta. Gerar PDF no servidor para esse caso seria complexidade desnecessária (princípio de simplicidade).

**Alternatives considered**: Reaproveitar o motor de PDF do servidor (Apache PDFBox/JasperReports, já usado em HU12/HU13) — descartado por enquanto por não haver requisito que o justifique; pode ser revisitado se o motorista precisar anexar o relatório a uma reclamação formal fora do sistema.

## 4. Como o Fechamento (HU12) passa a resolver o valor vigente

**Decision**: Ao montar cada `ItemFechamento`, o serviço de fechamento consulta, para o `Trajeto` da entrega, o `AjusteViagem` mais recente de cada campo (`KM_IDA`, `KM_VOLTA`, `TARIFA_APLICADA`, `VALOR_PEDAGIO`); se existir, usa o valor ajustado; senão, usa o valor final consolidado do `Trajeto`. Isso é uma pequena extensão da lógica de `HU12`, documentada como dependência cruzada em `data-model.md` desta HU e em `../HU12-gerar-fechamento-quinzenal/data-model.md`.

**Rationale**: É exatamente o que FR-006 e RN13 exigem — sem essa extensão, o ajuste do motorista nunca chegaria a afetar o pagamento, esvaziando o propósito da HU.

**Alternatives considered**: Nenhuma — é a única forma de cumprir FR-006.
