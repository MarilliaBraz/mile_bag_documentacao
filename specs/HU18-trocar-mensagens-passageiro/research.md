# Fase 0 — Pesquisa e Decisões Técnicas: HU18

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

## 1. Canal de acesso do passageiro

**Decision**: WhatsApp Cloud API (Meta) como canal principal, e-mail self-hosted (SMTP/IMAP próprio, não um provedor comercial) como canal complementar/alternativo. Quando a entrega tem os dois contatos, a mensagem sai pelos dois; quando só um está disponível, sai só por ele (RD14).

**Contexto**: esta decisão estava pendente desde a sessão de trabalho de 2026-09-08 (`../../sessao/2026-09-08.md`), que já havia identificado três alternativas, mas deixou a escolha final para quando o ciclo spec-kit fosse gerado. Confirmada em 2026-09-09.

**Alternativas consideradas**:

1. **Link público de acesso único por entrega (auto-hospedado, sem custo)** — o passageiro receberia um link para uma página web da entrega. **Descartada** por dois motivos: (a) ainda seria preciso *entregar* esse link a ele por algum canal — SMS ou WhatsApp, ambos pagos, ou e-mail, que nem sempre está disponível (ver alternativa 2) —, então não elimina a dependência de um canal externo, só adiciona uma etapa; (b) um link que o passageiro precisa abrir manualmente tem taxa de abertura pior do que uma mensagem de WhatsApp com notificação nativa do próprio celular, contrariando o objetivo de garantir que o aviso chegue (`../../evidencias/reclame-aqui-pack-and-go.md`, reclamações de horário não avisado).
2. **Somente e-mail** — grátis, sem exceção a RNF08. **Descartada** como única opção porque a captura de contato do passageiro, hoje, é mais confiável para telefone do que para e-mail: `../../evidencias/pesquisa-entregadores.md` (item 8) aponta telefone incorreto como problema em 66,7% dos casos, mas não relata ausência de telefone — enquanto o e-mail no telex WorldTracer é um campo frequentemente ausente (RD02 já prevê essa lacuna: "e-mail, quando ausente, faz com que a mensageria daquela entrega opere só por WhatsApp"). Usar só e-mail deixaria uma fração relevante de entregas sem nenhum canal funcional.
3. **WhatsApp (exceção a RNF08) + e-mail como complemento — a escolhida** — reconhece que WhatsApp já é, na prática, o canal que motoristas usam informalmente para isso (`../../evidencias/pesquisa-entregadores.md`, item 16, frequência 5/5) — ou seja, não introduz um canal novo para o passageiro aprender, apenas formaliza um que ele já espera. O custo (Meta cobra por conversa fora de mensagens iniciadas pelo próprio usuário) é tratado como custo operacional do tenant, não da "pilha do piloto" (RNF08 continua valendo para o resto do sistema — Tesseract, Valhalla/OSRM, PostgreSQL etc.). E-mail entra como complemento gratuito, não substituto: quando disponível, é enviado em paralelo, dando redundância sem custo adicional.

**Rationale da combinação**: nenhum canal isolado cobre 100% dos casos com custo zero — a escolha reflete a mesma lógica de "aceitar uma exceção pontual e justificada" já usada pelo projeto para revisar RN12 na sessão de 2026-09-08, em vez de recusar um recurso de alto valor por apego rígido a uma restrição genérica.

## 2. E-mail self-hosted, não um provedor comercial de e-mail transacional

**Decision**: o canal de e-mail usa um servidor SMTP/IMAP próprio (ex.: Postfix + Dovecot, em contêiner de `mile_bag_infra`), não um serviço comercial de e-mail transacional (ex.: SendGrid, Postmark, Amazon SES).

**Rationale**: diferente do WhatsApp — que só existe como serviço proprietário, não há alternativa livre —, e-mail tem uma implementação madura em software livre. Usar um provedor comercial para e-mail criaria uma segunda exceção a RNF08 sem necessidade, já que a alternativa gratuita e auto-hospedada é tecnicamente viável e é exatamente o tipo de solução que RNF08 pede.

**Alternatives considered**: Provedor comercial de e-mail transacional — descartado por criar uma exceção evitável; a única razão para usá-lo seria simplicidade operacional, que não supera o princípio já estabelecido de manter a pilha livre sempre que houver alternativa viável.

## 3. Associação de mensagens recebidas à entrega correta

**Decision**: no e-mail, cada entrega tem um endereço de resposta (`Reply-To`) único (ex.: `entrega-{entregaId}@mensagens.milebag...`), tornando a associação exata e sem ambiguidade. No WhatsApp, a Cloud API não oferece esse mecanismo — mensagens recebidas trazem apenas o número de telefone do remetente —, então a associação usa o telefone para localizar a entrega **em aberto** (não encerrada) mais recente com aquele contato; se houver mais de uma entrega em aberto com o mesmo telefone (Edge Case do spec), o sistema sinaliza a ambiguidade em vez de escolher silenciosamente.

**Rationale**: e-mail permite uma solução exata (endereço único), então não há razão para usar uma heurística ali. WhatsApp não oferece esse recurso nativamente — threads da Cloud API são por número de telefone, não por assunto/entrega —, então uma heurística é inevitável; a resolvida (entrega em aberto mais recente) cobre o caso comum (um passageiro normalmente tem no máximo uma entrega em andamento por vez) e sinaliza, em vez de mascarar, o caso raro de ambiguidade.

**Alternatives considered**: Pedir ao passageiro que inclua um código da entrega na mensagem de WhatsApp — descartado por adicionar fricção a um canal que deve ser o mais simples possível para quem não tem conta no sistema (RI12).

## 4. Janela de 24 horas e modelos de mensagem (WhatsApp Business)

**Decision**: mensagens automáticas (notificações de status) e mensagens manuais do motorista enviadas mais de 24 horas depois da última mensagem do passageiro usam um modelo de mensagem (*template*) pré-aprovado pela Meta, em vez de texto livre — restrição própria da WhatsApp Cloud API para mensagens iniciadas pela empresa fora da "janela de atendimento ao cliente" de 24h.

**Rationale**: é uma regra da própria plataforma WhatsApp Business, não uma escolha do projeto — sem isso, mensagens automáticas simplesmente falhariam ao tentar sair fora da janela. Como a maior parte das notificações desta HU (viagem iniciada, a caminho, chegada, comprovante) tende a acontecer sem que o passageiro tenha mandado mensagem recentemente, o uso de templates é a regra, não a exceção, para o tráfego automático.

**Alternatives considered**: Nenhuma — é uma restrição técnica da API externa, não uma decisão de design.

## 5. Conjunto de eventos que disparam notificação automática

**Decision**: cinco eventos disparam notificação — viagem iniciada (HU04), marco "a caminho" (HU20), marco "chegada" (HU20), comprovante de entrega registrado (HU06), e ocorrência registrada/BDO reaberto (HU07). Ver FR-005 do `spec.md`.

**Contexto**: também pendente desde 2026-09-08 ("validar se dispara em todos os eventos do ciclo de vida da entrega (RD05) ou só nos citados explicitamente"). RF17 usa "ex.:" antes de citar exemplos, deixando a lista implicitamente aberta.

**Rationale**: os quatro primeiros já estavam nomeados em RF17/RF19. O quinto (ocorrência) foi incluído porque é justamente o tipo de evento por trás da queixa mais citada nas evidências de campo — o passageiro não sendo avisado quando algo dá errado (`../../evidencias/reclame-aqui-pack-and-go.md`). Eventos anteriores do ciclo de vida (BDO capturado, autoatribuição) não geram notificação — são passos internos da operação, sem relevância para o passageiro antes de a entrega estar de fato a caminho.

**Alternatives considered**: Notificar em todas as transições de RD05 sem exceção — descartado porque BDO capturado/autoatribuição não têm nenhum significado útil para o passageiro (ele não sabe, nem precisa saber, que o sistema processou um documento internamente).
