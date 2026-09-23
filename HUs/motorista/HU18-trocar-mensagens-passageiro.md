# HU18 — Trocar mensagens com o passageiro

**Persona:** Motorista

**Como** motorista,
**eu quero** enviar e receber mensagens do passageiro por Telegram e/ou e-mail, vinculadas à entrega que estou fazendo, incluindo avisos automáticos de status,
**para que** eu não precise usar meu WhatsApp ou telefone pessoal para resolver imprevistos da entrega, e o passageiro fique informado sem que eu precise ligar.

**Requisito(s) relacionado(s):** RF17, RD02, RD14, RI12

**Critérios de aceite:**
- Devo poder ver, para cada entrega, uma única conversa com o passageiro daquela entrega — sem misturar mensagens de outras entregas, mesmo quando a troca acontece em dois canais (Telegram e e-mail) (RD14).
- Devo poder enviar uma mensagem de texto ao passageiro a partir da tela da entrega, com o mínimo de toques possível; o sistema escolhe o canal automaticamente — e-mail sempre que capturado, Telegram assim que o passageiro tiver iniciado a conversa a partir do convite recebido por e-mail — sem eu precisar escolher manualmente (RI12, RD14).
- Devo receber a resposta do passageiro — mandada por ele pelo próprio Telegram ou pelo próprio e-mail — na mesma conversa, mesmo ele não tendo conta no sistema (RD14).
- O sistema deve registrar automaticamente, na mesma conversa, notificações de mudança de status da entrega (ex.: "saiu para entrega"), sem que eu precise digitá-las (RF17).
- Se a entrega não tiver e-mail do passageiro capturado no BDO, devo ver esse aviso claramente, sem uma conversa "vazia" que pareça um erro — sem e-mail não há como convidar o passageiro ao Telegram (RD02).
- O passageiro deve conseguir acessar e responder a essa conversa pelo próprio aplicativo de Telegram (gratuito, após tocar uma vez no link de convite recebido por e-mail) ou cliente de e-mail que já usa, sem login nem cadastro no sistema do Milebag (RI12, RD14).

**Fora do escopo desta HU:** ligação de voz, chamada em vídeo, avaliação do motorista pelo passageiro e qualquer coisa que dependa de o passageiro ter uma conta no sistema — nenhum desses pontos foi pedido nem decidido.
