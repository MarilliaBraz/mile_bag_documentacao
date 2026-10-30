# HU32 — Ser avisado com som quando chega uma bagagem nova

**Persona:** Motorista

**Como** motorista,
**eu quero** ouvir um aviso sonoro sempre que um BDO novo chegar por e-mail,
**para que** eu saiba na hora que há uma bagagem pronta para retirar no aeroporto, sem precisar ficar conferindo o painel.

**Requisito(s) relacionado(s):** RF25, RD18, RI20, RF21, RF02, RNF11

**Critérios de aceite:**
- Quando um BDO novo chega pelo e-mail da empresa, todos os motoristas ativos da empresa são avisados; motoristas de outras empresas, nunca (RNF01).
- Com o aplicativo aberto, em qualquer tela: toca um sinal sonoro curto, o aparelho vibra (quando permite) e aparece "Nova bagagem para retirar no aeroporto", com o número do BDO e o atalho "Ver" para o painel.
- Com o aplicativo fechado: chega uma notificação do sistema com o som do aparelho; ao tocá-la, o aplicativo abre no painel.
- A notificação com o aplicativo fechado só vale para quem a ativou na Conta; a Conta mostra se está ativada, desativada, bloqueada no navegador ou indisponível no aparelho.
- Sair da conta desativa as notificações daquele aparelho.
- BDO capturado por fotografia e entrega reaberta não disparam o aviso.
- Um mesmo BDO não avisa duas vezes no mesmo aparelho.
- Sem conexão, o aviso aparece quando a conexão voltar, se o BDO ainda estiver disponível.
