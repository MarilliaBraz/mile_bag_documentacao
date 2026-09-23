# mile_bag_documentacao

Repositório de documentação do projeto **Milebag — Gestão de Última Milha de Bagagens**, sistema web SaaS multi-tenant para digitalizar a devolução de bagagens extraviadas no transporte aéreo brasileiro (TCC do curso de Análise e Desenvolvimento de Sistemas, Faculdade SENAI FATESG).

## Estrutura

```
mile_bag_documentacao/
├── evidencias/    # Documentos formais do projeto (TCC, TAP, etc.)
├── requisitos/    # Especificação de requisitos, derivada das evidências
├── HUs/           # Histórias de usuário, derivadas dos requisitos funcionais
├── specs/         # Especificações spec-kit (spec.md por feature), derivadas das HUs
└── sessao/        # Registro do que foi feito em cada sessão de trabalho
```

### `evidencias/`

Documentos oficiais do trabalho acadêmico e do projeto, incluindo o documento principal (introdução, escopo, Termo de Abertura do Projeto — TAP), nos formatos original (`.docx`) e em Markdown para leitura/versionamento mais simples.

### `requisitos/`

Especificação de requisitos funcionais, não funcionais, regras de negócio, regras de domínio e regras de interface, extraída e detalhada a partir do documento em `evidencias/`.

### `HUs/`

Histórias de usuário, organizadas por persona (motorista, administrador do tenant, administrador da plataforma), derivadas dos requisitos funcionais em `requisitos/`.

### `specs/`

Especificações no formato spec-kit, geradas a partir das HUs em `HUs/`. Usado pelo fluxo `/speckit-*` (Claude Code) para planejamento e geração de tarefas.

- `001-milebag-user-stories/` — spec consolidada com as 16 HUs originais (derivadas do TAP) agrupadas em 3 User Stories priorizadas (visão geral do produto). HU17 a HU21 (ver abaixo) foram definidas depois, diretamente em sessão de trabalho, e não estão incluídas nessa consolidação.
- `HU01-.../` a `HU21-.../` — uma pasta por HU (21 ao todo, todas com ciclo spec-kit completo desde 2026-09-09): `spec.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/`, `quickstart.md` e `tasks.md`. `plan.md`/`research.md` de cada HU referenciam por link relativo os equivalentes em `001-milebag-user-stories/` para não repetir a definição da stack e da Constitution Check. `tasks.md` segue a fase única User Story 1 (a própria HU) — Setup → Foundational → US1 🎯 MVP → Polish —, sem tarefas de teste (não solicitadas nos specs). HU18 (mensageria) usa a API de bots do Telegram (exceção pontual a RNF08, documentada em `requisitos/02-requisitos-nao-funcionais.md` — trocada de WhatsApp Cloud API em 2026-09-23 para manter o orçamento zerado) e e-mail self-hosted; define a interface `MensagemService`, consumida por HU04/HU06/HU07/HU20 para notificação automática ao passageiro. HU19 (painel de entregas do dia) e HU21 (ligação direta) reaproveitam entidades/endpoints já modelados por HU02/HU04/HU05; HU20 (marcos de progresso) reaproveita o endpoint de checkpoint de HU04.

### `sessao/`

Um arquivo por sessão de trabalho (`AAAA-MM-DD.md`), documentando o que foi feito, decisões tomadas e próximos passos — histórico de andamento do projeto ao longo do tempo.

## Repositórios relacionados

- [`mile_bag_api`](https://github.com/MarilliaBraz/mile_bag_api) — back-end (Java/Spring Boot)
- [`mile_bag_app`](https://github.com/MarilliaBraz/mile_bag_app) — front-end / aplicação do motorista (React)
- [`mile_bag_prototipo`](https://github.com/MarilliaBraz/mile_bag_prototipo) — protótipo navegável (React) das 16 HUs originais, sem back-end real (HU17 ainda não implementada lá)
- [`mile_bag_infra`](https://github.com/MarilliaBraz/mile_bag_infra) — infraestrutura e implantação
- [`mile_bag_audite`](https://github.com/MarilliaBraz/mile_bag_audite) — constituição e convenções técnicas do projeto
