# Fase 0 — Pesquisa e Decisões Técnicas: HU18

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

**Revisão de 2026-09-23**: canal de mensageria instantânea trocado de WhatsApp Cloud API para a API de bots do Telegram, a pedido da administração/product owner, para eliminar o risco de custo por conversa (WhatsApp Business cobra fora de mensagens iniciadas pelo próprio usuário) e manter RNF08 ("operar sem custo de licenciamento") satisfeito em qualquer volume de uso, não só no piloto. As decisões 1, 3 e 4 desta página foram reescritas; as decisões 2 e 5 (e-mail self-hosted; conjunto de eventos notificados) não mudam e permanecem como estavam.

## 1. Canal de acesso do passageiro

**Decision**: API de bots do Telegram como canal principal de mensageria instantânea, e-mail self-hosted (SMTP/IMAP próprio) como canal complementar **e como via obrigatória de convite ao Telegram** (ver decisão 3). Quando a entrega tem e-mail capturado, a mensagem inicial sai por e-mail (contendo o convite ao Telegram) e por e-mail sempre que enviada; o Telegram passa a estar disponível assim que o passageiro tocar no link do convite pelo menos uma vez.

**Contexto**: revisão da decisão original de 2026-09-09 (WhatsApp Cloud API + e-mail), que já reconhecia o custo por conversa como uma exceção pontual a RNF08 "tratada como custo operacional do tenant". Essa aceitação deixou de valer em 2026-09-23: o projeto decidiu manter o orçamento zerado também para este canal, não só para o restante da pilha.

**Alternativas consideradas**:

1. **Manter WhatsApp Cloud API** — descartada pelo motivo acima: custo por conversa fora da janela de 24h, verificação comercial junto à Meta (Business Manager) e templates pré-aprovados são atrito operacional incompatível com "orçamento zerado" em qualquer escala além do piloto.
2. **Somente e-mail** — mesma objeção já registrada na decisão original: captura de e-mail no BDO é menos confiável que a de telefone (RD02), deixaria uma fração de entregas sem canal de mensageria instantânea. Ainda descartada como única opção, mas agora e-mail ganha um papel novo e crítico (ver decisão 3) em vez de ser só complemento.
3. **SMS** — descartada por ser um serviço pago por mensagem em qualquer gateway disponível no Brasil, a mesma objeção de custo que motivou abandonar o WhatsApp.
4. **API de bots do Telegram + e-mail como via de convite — a escolhida** — grátis em qualquer volume (sem cobrança por mensagem, conversa ou verificação comercial), API pública e simples (um bot é criado em minutos via `@BotFather`, sem processo de aprovação), e evita por completo a complexidade da janela de 24h/templates do WhatsApp (ver decisão 4, seção removida nesta revisão). O custo desta escolha não é financeiro, é de fricção: diferente do WhatsApp (que podia mandar uma mensagem "fria" para qualquer número, via template), a API de bots do Telegram **não permite** que o sistema inicie contato com um usuário que nunca interagiu com o bot — o passageiro precisa tocar em um link de convite (`t.me/<bot>?start=<entregaId>`) e abrir o Telegram pelo menos uma vez por entrega. Essa fricção é aceita conscientemente em troca do custo zero.

**Rationale da combinação**: a mesma lógica já usada pelo projeto para aceitar uma exceção pontual e justificada a uma restrição genérica (RN12, sessão de 2026-09-08) — agora aplicada de novo, trocando qual exceção é aceitável: fricção de um toque extra do passageiro é preferível a um custo que escala com o volume de entregas.

**Limitação aceita conscientemente**: quando a entrega não tem e-mail do passageiro capturado no BDO, não há via de convite ao Telegram — a entrega fica sem canal de mensageria instantânea (mas continua funcional pelo restante do sistema; apenas HU18 fica indisponível para ela). RD02 já registrava e-mail como o campo mais frequentemente ausente do BDO (menos confiável que telefone); esta revisão inverte qual campo é crítico para a mensageria (antes: telefone; agora: e-mail) — ver `requisitos/04-regras-dominio.md` (RD02).

## 2. E-mail self-hosted, não um provedor comercial de e-mail transacional

*(sem alterações nesta revisão — ver decisão original)*

**Decision**: o canal de e-mail usa um servidor SMTP/IMAP próprio (ex.: Postfix + Dovecot, em contêiner de `mile_bag_infra`), não um serviço comercial de e-mail transacional (ex.: SendGrid, Postmark, Amazon SES).

**Rationale**: diferente do canal de mensageria instantânea — que só existe como serviço proprietário de terceiros, não há alternativa livre —, e-mail tem uma implementação madura em software livre. Usar um provedor comercial para e-mail criaria uma segunda exceção a RNF08 sem necessidade.

## 3. Vínculo do Telegram à entrega e associação de mensagens recebidas

**Decision**: cada entrega tem um link de convite próprio (`https://t.me/<bot>?start=<entregaId>`), enviado por e-mail. Quando o passageiro toca nele e abre o Telegram, o bot recebe um comando `/start` com o `entregaId` como parâmetro (`payload` nativo do Telegram, gerado pelo próprio link — não é um código que o passageiro digita) e grava esse vínculo (`chat_id` do Telegram ↔ `entregaId`) de forma **determinística**, sem ambiguidade — diferente da associação por telefone do WhatsApp (decisão original), que dependia de uma heurística.

Esse vínculo determinístico cobre apenas o **primeiro contato** de cada entrega. Depois de vinculado, o passageiro tem uma única conversa (`chat_id`) com o bot da plataforma (FR-010 — um bot só, não um por tenant) — se ele tiver duas entregas em aberto simultaneamente e responder de forma genérica (sem tocar em outro link de convite), uma mensagem recebida nesse `chat_id` é associada à entrega em aberto mais recente vinculada àquele `chat_id`; havendo mais de uma, o sistema sinaliza a ambiguidade para conferência — mesma resposta de contingência já aceita na decisão original para o WhatsApp, agora um caso mais raro (só ocorre quando há 2+ entregas simultâneas para o mesmo passageiro), não a regra geral (que era a associação por telefone, sempre sujeita a ambiguidade).

No e-mail, cada entrega continua com um endereço de resposta (`Reply-To`) único (ex.: `entrega-{entregaId}@mensagens.milebag...`), tornando a associação por e-mail sempre exata — inalterado desta revisão.

**Rationale**: o `/start <payload>` é um mecanismo nativo da Bot API do Telegram feito exatamente para este cenário (vincular uma conversa a um contexto de origem) — usá-lo resolve por completo o problema de associação para o caso comum (uma entrega em aberto por vez), que era só parcialmente resolvido pela heurística de telefone do WhatsApp. A ambiguidade remanescente (2+ entregas simultâneas, resposta fora de um novo link) é aceita pelo mesmo motivo já registrado na decisão original: sinalizar é preferível a associar silenciosamente errado.

**Alternatives considered**: Pedir ao passageiro que digite um código da entrega na primeira mensagem — descartada por ser estritamente pior do que o `/start <payload>` nativo, que já faz isso sem exigir nenhuma digitação do passageiro (RI12, mínimo de fricção).

## 4. ~~Janela de 24 horas e modelos de mensagem~~ — não se aplica ao Telegram

**Removida nesta revisão.** A API de bots do Telegram não impõe janela de atendimento nem exige modelos de mensagem pré-aprovados para nenhum tipo de envio, automático ou manual — restrição que só existia porque era específica da WhatsApp Business API. `FR-008` e o Acceptance Scenario 6 do `spec.md` (ambos sobre essa restrição) foram removidos nesta revisão.

## 5. Conjunto de eventos que disparam notificação automática

*(sem alterações nesta revisão — ver decisão original)*

**Decision**: cinco eventos disparam notificação — viagem iniciada (HU04), marco "a caminho" (HU20), marco "chegada" (HU20), comprovante de entrega registrado (HU06), e ocorrência registrada/BDO reaberto (HU07). Ver FR-005 do `spec.md`.

**Rationale**: os quatro primeiros já estavam nomeados em RF17/RF19. O quinto (ocorrência) foi incluído porque é justamente o tipo de evento por trás da queixa mais citada nas evidências de campo — o passageiro não sendo avisado quando algo dá errado (`../../evidencias/reclame-aqui-pack-and-go.md`).
