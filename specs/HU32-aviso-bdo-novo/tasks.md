# Tasks: HU32 — Ser avisado com som quando chega uma bagagem nova

- [x] T001 `V39__inscricao_push.sql` (RLS, único por tenant e endpoint)
- [x] T002 Domínio `business/notificacao`: `InscricaoPush`, repository, `InscricaoPushService`, `NotificacaoController`, regras em `SecurityConfig`
- [x] T003 `BdoRecebidoPorEmail` publicado por `BdoService.criarAutomatico`; `NotificadorBdoNovo` + `EnviadorPush` (VAPID); `PushProperties`; `UsuarioConsultaService.idsDosMotoristasAtivos`
- [x] T004 Testes da API (ver plan.md): 267 testes, nenhuma falha
- [x] T005 Infra: geração das chaves VAPID no `implantar.sh`, variáveis no compose e nos `.env.example`
- [x] T006 App: `useAvisoBdoNovo`, `AvisoBdoNovo`, som, BDOs vistos, montado em `TelaMotorista`; textos pt/es/en
- [x] T007 App: `sw-push.js`, `notificacoesPush`, controle na Conta, sair remove a inscrição
- [x] T008 Validação na homologação (2026-10-28): com o app aberto na Conta, um BDO de origem e-mail inserido no banco gerou o aviso em 25 s, com o número do BDO e o sinal sonoro (dois osciladores do Web Audio); "Ver" abriu o painel com o BDO na lista; recarregar não repetiu o aviso. No Chrome de verdade: "Ativar avisos" gravou a inscrição (FCM); um push real com as chaves VAPID da homologação (mesma biblioteca e codificação da API) foi aceito (201) e virou notificação do sistema com a página fechada; sair da conta removeu a inscrição. A leitura de BDO por e-mail (`milebag.imap`) não está configurada em homologação, então o caminho e-mail → evento → push foi coberto pelos testes da API, não ponta a ponta
- [ ] T009 (pendente) Validar em celular real (Android e iPhone instalado na tela inicial), o som com o aparelho no carro e o caminho completo com a caixa de BDO por e-mail configurada
