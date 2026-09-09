# Contrato de API: Mensagens (HU18)

**Feature**: [../spec.md](../spec.md)

## `GET /api/v1/entregas/{entregaId}/mensagens`

Retorna a conversa completa da entrega — mensagens manuais e notificações automáticas, mais antiga primeiro.

- **Response 200**: `{ contatoDisponivel: { whatsapp: boolean, email: boolean }, mensagens: [{ id, autor, canal, tipo, conteudo, statusEnvio, criadoEm, tipoEvento? }] }`. Se `contatoDisponivel.whatsapp = false` e `contatoDisponivel.email = false`, `mensagens` vem vazio e o front-end exibe o aviso de "sem contato disponível" (FR-006).
- **Erros**:
  - `403` — a entrega não pertence ao motorista autenticado.
  - `404` — entrega não encontrada, ou não pertence ao tenant.

## `POST /api/v1/entregas/{entregaId}/mensagens`

Envia uma mensagem manual do motorista ao passageiro.

- **Request**: `{ "conteudo": string }`.
- **Response 201**: `Mensagem` criada, com `autor = MOTORISTA`, `tipo = MANUAL`, `canal` resolvido automaticamente (FR-003), `statusEnvio` inicial (`ENVIADA` ou `FALHOU`, dependendo do resultado imediato do envio).
- **Erros**:
  - `400` — `conteudo` vazio.
  - `404` — entrega sem nenhum contato disponível (FR-007) — mesmo aviso do `GET`.

## `POST /api/v1/webhooks/whatsapp`

Endpoint de entrada da WhatsApp Cloud API (Meta) — recebe mensagens enviadas pelo passageiro. Não é chamado pelo front-end do motorista; é chamado pela infraestrutura da Meta.

- **Request**: payload padrão de webhook da WhatsApp Cloud API (número de origem, conteúdo, timestamp).
- **Efeito**: cria uma `Mensagem` com `autor = PASSAGEIRO`, `canal = WHATSAPP`, `statusEnvio = RECEBIDA`, associada à entrega resolvida pelo número de telefone (ver `research.md`, item 3). Se houver ambiguidade (mais de uma entrega em aberto com o mesmo telefone), a mensagem é registrada como pendente de conferência, sinalizada ao administrador do tenant.
- **Response 200**: confirmação de recebimento (exigida pela Meta), sempre — mesmo em caso de ambiguidade, para não gerar reenvio automático do webhook.
- **Autenticação**: verificação de assinatura do webhook conforme especificação da Meta (não é autenticação de usuário do sistema).

## Recebimento de e-mail (não é um endpoint HTTP — listener IMAP)

O canal de e-mail não expõe endpoint HTTP para entrada — um processo interno consulta a caixa de entrada do servidor IMAP self-hosted (`mile_bag_infra/services/mail/`), identifica o `entregaId` a partir do endereço de destino (`entrega-{entregaId}@...`), e cria a `Mensagem` correspondente (`autor = PASSAGEIRO`, `canal = EMAIL`, `statusEnvio = RECEBIDA`) — sem a ambiguidade do canal WhatsApp, já que o endereço é único por entrega (ver `data-model.md`).
