# HU30 — Acionar alerta de emergência

**Persona:** Motorista (aciona) e administrador do tenant (atende)

**Como** motorista,
**eu quero** acionar um alerta de emergência de qualquer tela do aplicativo, com a minha localização,
**para que** a empresa saiba na hora que eu preciso de ajuda e onde estou.

**Requisito(s) relacionado(s):** RF23, RD16, RI18, RNF03

**Critérios de aceite:**
- Em qualquer tela do aplicativo do motorista, devo chegar ao envio do alerta com no máximo dois toques (abrir → confirmar).
- A mesma tela oferece a ligação direta para o 190.
- O alerta registra minha posição quando o GPS responde, mas é enviado mesmo sem posição.
- Também registra data e hora e a entrega em andamento, se houver.
- Os administradores da empresa recebem um e-mail imediato com meu nome, a hora e um link para a posição no mapa.
- Sem conexão, a tela me diz que o alerta não pode ser enviado e destaca a ligação para o 190.
- Depois de enviado, vejo a confirmação com o horário e posso cancelar o alerta se acionei por engano.
- Acionar de novo com um alerta em aberto não cria um segundo alerta.
- Como administrador do tenant, vejo em destaque, em todas as telas do back-office, os alertas em aberto, e posso marcá-los como atendidos com uma observação. O histórico de alertas fica disponível e nunca é apagado.
- Um motorista não vê alertas de outros motoristas; um tenant não vê alertas de outro tenant (RNF01).
