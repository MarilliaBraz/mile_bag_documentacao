# Implementation Plan: HU17 — Conferir e corrigir meu relatório quinzenal

**Branch**: `HU17-conferir-corrigir-relatorio-quinzenal` | **Date**: 2026-08-21 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `mile_bag_documentacao/specs/HU17-conferir-corrigir-relatorio-quinzenal/spec.md`

## Summary

Relatório sob demanda (não persistido) das entregas do motorista autenticado no período de fechamento em andamento, com os valores vigentes usados no cálculo do pagamento, pronto para impressão. Para cada entrega, o motorista pode registrar um Ajuste de viagem — uma correção pontual em quilometragem, tarifa aplicada ou valor de pedágio, sempre com justificativa obrigatória — sem jamais sobrescrever os valores finais consolidados do Trajeto (HU04, regenerado 2026-09-09). O fechamento (HU12) passa a consumir o valor vigente (ajustado, se houver) em vez do valor bruto consolidado do trajeto.

## Technical Context

Stack completa em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md#technical-context). Específico desta HU:

**Storage**: nova tabela `ajuste_viagem`, apenas inserida (nunca atualizada nem apagada) — histórico completo por design, coerente com o princípio de auditabilidade.

**Impressão do relatório**: renderização client-side com CSS de impressão (`@media print`) no front-end, sem gerar PDF no servidor — diferente do relatório de fechamento (HU12/HU13), que é um documento formal para a companhia aérea e por isso usa o motor de PDF do servidor (Apache PDFBox/JasperReports). O relatório desta HU é uma conferência pessoal do motorista, sem exigência de identidade visual do tenant; ver `research.md`.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates avaliados em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md#constitution-check). Reavaliação específica desta HU:

| Gate | Avaliação |
|---|---|
| Confiabilidade e rastreabilidade dos dados | PASS — é a própria essência desta HU: todo ajuste é um registro aditivo, com autor e data, nunca uma sobrescrita (RD13, alinhado a `CONSTITUTION.md` §2.1 e §2.2) |
| Segurança e privacidade por padrão | PASS — um motorista só acessa e ajusta suas próprias entregas (FR-007); isolamento adicional dentro do isolamento por tenant já existente (RNF01) |
| Simplicidade antes de generalidade | PASS — sem workflow de aprovação (decisão explícita da sessão que originou esta HU); sem geração de PDF no servidor para um relatório de conferência pessoal |

Nenhuma violação identificada.

## Project Structure

### Documentation (this feature)

```text
mile_bag_documentacao/specs/HU17-conferir-corrigir-relatorio-quinzenal/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
└── contracts/
```

### Source Code (trechos relevantes a esta HU)

```text
mile_bag_api/src/main/java/com/marillia/milebag/business/
└── viagem/
    ├── controller/       # endpoints de relatório do motorista e de registro/consulta de ajuste
    ├── service/          # RelatorioMotoristaService, AjusteViagemService (resolução do valor vigente)
    ├── repository/       # AjusteViagemRepository
    └── model/            # entidade AjusteViagem

mile_bag_app/src/features/motorista/
└── relatorio-quinzenal/  # tela de relatório imprimível + formulário de ajuste com justificativa obrigatória
```

**Structure Decision**: `AjusteViagem` fica em `business/viagem`, junto da entidade `Trajeto` (HU04, renomeada de `Viagem` em 2026-09-09) — é a mesma decisão de agrupamento já tomada em HU04 (viagem como pacote próprio, irmão de `business/rota`); um ajuste é conceitualmente parte do agregado da viagem, não um domínio à parte. Evita um pacote `business/ajuste` isolado para uma única entidade pequena, mesmo raciocínio aplicado em HU16 para `PlanoAssinatura`.

## Complexity Tracking

*Não aplicável — nenhuma violação de gate identificada.*
