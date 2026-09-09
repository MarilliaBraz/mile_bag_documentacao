# Implementation Plan: HU02 — Autoatribuir a entrega

**Branch**: `HU02-autoatribuir-entrega` | **Date**: 2026-08-20 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `mile_bag_documentacao/specs/HU02-autoatribuir-entrega/spec.md`

## Summary

Atribuição do motorista responsável por uma entrega, a partir de um BDO disponível — capturado por fotografia (HU01) ou recebido automaticamente por e-mail. Segunda etapa do ciclo de entrega (User Story 1 do spec guarda-chuva). Esta HU também implementa o recebimento automático do BDO por e-mail (RF21), a via principal de entrada, dobrada como critério de aceite aqui por ser um requisito puramente automático sem HU própria.

## Technical Context

Stack completa em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md). Específico desta HU:

- **Back-end** (`mile_bag_api`): pacote `business/entrega`, criação do registro de Entrega a partir de um BDO confirmado (de qualquer origem) e associação ao motorista autenticado (via claim do JWT). Novo componente `BdoEmailListener` em `business/bdo`, que monitora, via IMAP, a caixa de entrada dedicada de cada tenant no servidor de e-mail self-hosted já decidido em HU18 (Postfix + Dovecot, `mile_bag_infra`), faz o parsing do telex WorldTracer em texto estruturado (sem OCR, diferente de HU01) e cria BDOs com `origem = EMAIL_AUTOMATICO`.
- **Front-end** (`mile_bag_app`, PWA motorista): ação de autoatribuição na feature `motorista/captura-bdo` (continuação do fluxo de HU01), reaproveitada também a partir da lista de BDOs disponíveis do painel (HU19), e listagem de entregas em andamento.
- Requer controle de concorrência (impedir dupla atribuição) — tratado como constraint de unicidade no back-end, não como decisão de stack nova.
- Provisionamento da caixa de entrada por tenant: criada automaticamente ao cadastrar o tenant (HU14), reaproveitando o mesmo mecanismo de provisionamento sem infraestrutura dedicada de RNF10 — endereço único por tenant no domínio da plataforma, não uma conta de e-mail comercial separada.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates detalhados no plano-mãe. Para esta HU:

| Gate | Avaliação |
|---|---|
| Separação `core`/`business` (backend) | PASS — regra de atribuição e o listener de e-mail em `business/entrega`/`business/bdo`, sem lógica de negócio em `core` |
| Segurança e privacidade por padrão | PASS — motorista responsável é sempre o usuário autenticado (JWT), nunca um parâmetro livre vindo do cliente; a caixa de e-mail é isolada por tenant, sem cruzamento entre tenants |
| Operar sem custo de licenciamento (RNF08) | PASS — reaproveita a mesma infraestrutura self-hosted de e-mail já decidida (e já avaliada quanto a RNF08) em HU18, sem provedor comercial novo |

Nenhuma violação. Complexity Tracking não se aplica.

## Project Structure

### Documentation (this feature)

```text
mile_bag_documentacao/specs/HU02-autoatribuir-entrega/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── contracts/
└── quickstart.md
```

### Source Code (trechos relevantes a esta HU)

```text
mile_bag_api/src/main/java/com/marillia/milebag/business/entrega/
├── controller/     # endpoint de autoatribuição e listagem
├── service/        # regra de unicidade do motorista responsável
├── repository/
└── model/          # entidade Entrega

mile_bag_api/src/main/java/com/marillia/milebag/business/bdo/
├── mail/           # BdoEmailListener (IMAP), BdoTelexParser (parsing do texto estruturado)
└── (demais pacotes já existentes desde HU01: controller/, service/, repository/, model/, mapper/)

mile_bag_app/src/features/motorista/captura-bdo/
└── (ação de autoatribuição encadeada à confirmação do BDO — HU01 — e reaproveitada a partir da lista de BDOs disponíveis do painel, HU19)
```

**Structure Decision**: Introduz o pacote `business/entrega` no backend, reaproveitado por todas as demais HUs do ciclo de entrega (HU03–HU08). Acrescenta `business/bdo/mail/` ao pacote já existente de HU01, para o listener e o parser do e-mail — mantém a entidade `Bdo` e sua origem em `business/bdo`, sem criar um pacote novo de topo só para RF21. No frontend, a ação vive na mesma feature de captura do BDO, por ser um passo sequencial do mesmo fluxo.
