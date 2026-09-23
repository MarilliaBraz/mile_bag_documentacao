# Contrato de API: Mensagens (HU18)

**Feature**: [../spec.md](../spec.md)

**Revisão de 2026-09-23**: webhook de entrada trocado de WhatsApp para Telegram; `contatoDisponivel` agora usa `telegram` (estado do vínculo) em vez de `whatsapp` (campo estático do BDO) — ver `../data-model.md`.

## `GET /api/v1/entregas/{entregaId}/mensagens`

Retorna a conversa completa da entrega — mensagens manuais e notificações automáticas, mais antiga primeiro.

- **Response 200**: `{ contatoDisponivel: { telegram: boolean, email: boolean }, mensagens: [{ id, autor, canal, tipo, conteudo, statusEnvio, criadoEm, tipoEvento? }] }`. Se `contatoDisponivel.email = false` (e portanto `telegram` também é sempre `false`, ver `data-model.md`), `mensagens` vem vazio e o front-end exibe o aviso de "sem contato disponível" (FR-006).
- **Erros**:
  - `403` — a entrega não pertence ao motorista autenticado.
  - `404` — entrega não encontrada, ou não pertence ao tenant.

## `POST /api/v1/entregas/{entregaId}/mensagens`

Envia uma mensagem manual do motorista ao passageiro.

- **Request**: `{ "conteudo": string }`.
- **Response 201**: `Mensagem` criada, com `autor = MOTORISTA`, `tipo = MANUAL`, `canal` resolvido automaticamente (FR-003) — por e-mail sempre que capturado (incluindo o link de convite ao Telegram enquanto `contatoDisponivel.telegram = false`, FR-003a), por Telegram também quando já houver vínculo —, `statusEnvio` inicial (`ENVIADA` ou `FALHOU`, dependendo do resultado imediato do envio).
- **Erros**:
  - `400` — `conteudo` vazio.
  - `404` — entrega sem nenhum contato disponível (FR-007) — mesmo aviso do `GET`.

## `POST /api/v1/webhooks/telegram`

Endpoint de entrada da Bot API do Telegram — recebe atualizações (mensagens e comandos) enviadas pelo passageiro. Não é chamado pelo front-end do motorista; é configurado como webhook do bot junto à API do Telegram (`setWebhook`).

- **Request**: objeto `Update` padrão da Bot API do Telegram (`message.chat.id`, `message.text`, `message.from`, e — quando o passageiro toca no link de convite — `message.text = "/start <entregaId>"`).
- **Efeito**:
  - Se `message.text` for `/start <entregaId>`: cria (ou confirma, se já existir) o `VinculoTelegram` daquele `chatId` com o `entregaId` recebido como parâmetro do comando (associação exata, sem heurística — `research.md`, item 3). Responde com uma mensagem de boas-vindas confirmando o vínculo.
  - Caso contrário (mensagem livre): cria uma `Mensagem` com `autor = PASSAGEIRO`, `canal = TELEGRAM`, `statusEnvio = RECEBIDA`, associada à entrega resolvida pelo `chatId` de origem, via o `VinculoTelegram` mais recente ainda em aberto (ver `research.md`, item 3). Se houver ambiguidade (mais de um vínculo em aberto para o mesmo `chatId`), a mensagem é registrada como pendente de conferência, sinalizada ao administrador do tenant.
- **Response 200**: confirmação de recebimento, sempre — mesmo em caso de ambiguidade, para não gerar reprocessamento automático da atualização pelo Telegram.
- **Autenticação**: verificação do cabeçalho `X-Telegram-Bot-Api-Secret-Token` (definido ao registrar o webhook via `setWebhook`), não é autenticação de usuário do sistema — mecanismo mais simples que a validação de assinatura HMAC da Cloud API do WhatsApp (versão original desta HU).

## Recebimento de e-mail (não é um endpoint HTTP — listener IMAP)

O canal de e-mail não expõe endpoint HTTP para entrada — um processo interno consulta a caixa de entrada do servidor IMAP self-hosted (`mile_bag_infra/services/mail/`), identifica o `entregaId` a partir do endereço de destino (`entrega-{entregaId}@...`), e cria a `Mensagem` correspondente (`autor = PASSAGEIRO`, `canal = EMAIL`, `statusEnvio = RECEBIDA`) — sem a ambiguidade do canal Telegram, já que o endereço é único por entrega (ver `data-model.md`).
