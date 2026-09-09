# Implementation Plan: HU18 — Trocar mensagens com o passageiro

**Branch**: `HU18-trocar-mensagens-passageiro` | **Date**: 2026-09-08 | **Spec-kit gerado em**: 2026-09-09 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `mile_bag_documentacao/specs/HU18-trocar-mensagens-passageiro/spec.md`

## Summary

Conversa por entrega entre motorista e passageiro, combinando mensagens manuais e notificações automáticas de status, entregues por WhatsApp Cloud API (canal principal, exceção pontual a RNF08) e e-mail self-hosted (canal alternativo/complementar, dentro de RNF08). O passageiro nunca precisa de conta no sistema — responde pelo próprio WhatsApp ou cliente de e-mail.

## Technical Context

Stack completa em [`../001-milebag-user-stories/plan.md`](../001-milebag-user-stories/plan.md). Específico desta HU:

- **Back-end** (`mile_bag_api`): novo pacote `business/mensagem` — domínio próprio, já que `Mensagem` (RD14) não pertence a nenhum domínio existente. Integra-se com `business/viagem` (HU04/HU20) e `business/comprovante`/`business/ocorrencia` (HU06/HU07) via chamadas a `MensagemService.notificarAutomatica(entregaId, tipoEvento)` — interface já definida em HU20.
- **Canal WhatsApp**: cliente HTTP para a WhatsApp Cloud API (Meta), com webhook de entrada (`POST /api/v1/webhooks/whatsapp`) para receber respostas do passageiro. Exceção pontual a RNF08, já registrada em `../../requisitos/02-requisitos-nao-funcionais.md`.
- **Canal e-mail**: servidor SMTP/IMAP self-hosted (ex.: Postfix + Dovecot, em contêiner próprio de `mile_bag_infra`) — envio via SMTP, recebimento via endereço `Reply-To` único por entrega, consultado por um job/listener IMAP. Mantém-se dentro de RNF08 (software livre).
- **Front-end** (`mile_bag_app`, PWA motorista): nova feature `motorista/mensageria`, com a tela de conversa (linha do tempo) e o campo de envio de mensagem. Reaproveita a pasta já reservada por HU21 (`BotaoLigar.tsx`).
- **Único número/domínio por plataforma** (FR-010): um número de WhatsApp Business e um domínio de e-mail de envio compartilhados por todos os tenants — não há setup técnico por tenant, preservando RN09.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates detalhados no plano-mãe. Para esta HU:

| Gate | Avaliação |
|---|---|
| Separação `core`/`business` (backend) | PASS — `business/mensagem` isolado, com adaptadores de canal (WhatsApp, e-mail) como detalhes de infraestrutura dentro do próprio pacote, não no `core` |
| Segurança e privacidade por padrão | PASS — conteúdo de mensagens é dado pessoal do passageiro (LGPD, RNF03); acesso restrito ao motorista responsável pela entrega, mesma RLS por tenant do restante do domínio |
| Os 3 pilares: parametrização, ambiente, versão | PASS — credenciais da WhatsApp Cloud API e do servidor de e-mail são configuração de ambiente (`application-{profile}.yml`), nunca hardcoded |
| Exceção pontual a RNF08 | Documentada e restrita à integração com a WhatsApp Cloud API — ver `research.md` para as alternativas descartadas antes dessa decisão |

Nenhuma violação não documentada. **Complexity Tracking**: a exceção a RNF08 já está registrada como tal no próprio requisito (`requisitos/02-requisitos-nao-funcionais.md`), não como uma violação de gate desta HU.

## Project Structure

### Documentation (this feature)

```text
mile_bag_documentacao/specs/HU18-trocar-mensagens-passageiro/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── contracts/
└── quickstart.md
```

### Source Code (trechos relevantes a esta HU)

```text
mile_bag_api/src/main/java/com/marillia/milebag/business/mensagem/
├── controller/     # POST/GET de mensagens; webhook de entrada do WhatsApp
├── service/        # MensagemService (orquestra canal, notificações automáticas)
├── channel/        # WhatsAppClient (Cloud API), EmailChannel (SMTP/IMAP self-hosted)
├── repository/
└── model/          # Mensagem

mile_bag_app/src/features/motorista/mensageria/
├── components/     # Conversa.tsx (linha do tempo), CampoMensagem.tsx, AvisoSemContato.tsx
│                    # BotaoLigar.tsx (já reservado por HU21)
├── hooks/
├── services/
└── types/

mile_bag_infra/services/
└── mail/            # Postfix + Dovecot, contêiner próprio para o canal de e-mail self-hosted
```

**Structure Decision**: `business/mensagem` como domínio próprio (não aninhado sob `entrega` ou `viagem`), pois `Mensagem` é consumida por múltiplas outras HUs (HU04, HU06, HU07, HU20) como evento de saída, não como parte do ciclo de vida de nenhuma delas. Os dois canais (WhatsApp, e-mail) ficam isolados num subpacote `channel/`, para que a lógica de negócio (`MensagemService`) não dependa dos detalhes de cada integração externa.
