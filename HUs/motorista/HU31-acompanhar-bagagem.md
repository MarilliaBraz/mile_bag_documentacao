# HU31 — Acompanhar a bagagem em tempo real

**Persona:** Passageiro (acompanha), motorista (compartilha a posição) e administrador do tenant (acompanha)

**Como** passageiro que vai receber a bagagem,
**eu quero** receber um link "Acompanhe sua bagagem" assim que o motorista sair para a minha entrega,
**para que** eu veja onde o motorista está e me organize para recebê-lo, sem precisar ligar perguntando.

**Requisito(s) relacionado(s):** RF24, RN16, RD17, RI19, RF17, RNF03, RNF11

**Critérios de aceite:**
- Ao iniciar a viagem, o passageiro recebe o link junto do aviso "O motorista iniciou o trajeto…", por e-mail e, se já tiver vinculado a conversa no Telegram, também pelo Telegram.
- Os administradores da empresa recebem o mesmo link por e-mail.
- Sem e-mail do passageiro no BDO, o link não é enviado ao passageiro (não há canal), mas continua indo aos administradores.
- O link abre sem login, no celular, e mostra a empresa, o número do BDO, a etapa da entrega, o mapa com a posição do motorista e o destino, e a hora da última atualização.
- A página se atualiza sozinha enquanto a viagem estiver em andamento.
- Enquanto há viagem em andamento e o aplicativo do motorista está aberto, a posição dele é enviada a cada 15 segundos, de qualquer tela do aplicativo.
- Com o aplicativo minimizado, a tela apagada ou sem sinal, a página avisa há quanto tempo a posição não é atualizada.
- Depois do comprovante, a página mostra "Entregue"; depois de uma ocorrência, "Não foi possível entregar nesta tentativa" (com a nova janela, se reagendada). Em nenhum dos dois casos mostra mais a posição.
- Só a última posição é guardada; o percurso não fica registrado para quem tem o link.
- Link inexistente mostra "Link de acompanhamento inválido".
- Uma nova tentativa de entrega gera um link novo; o anterior mostra o resultado da tentativa dele.
- A página nunca mostra o telefone, o e-mail ou o nome completo do motorista.
- Um link não dá acesso a nenhum outro dado do tenant (RNF01).
