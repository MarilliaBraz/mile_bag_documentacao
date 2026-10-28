# Tasks: HU32 — Ser avisado com som quando chega uma bagagem nova

- [ ] T001 `V39__inscricao_push.sql` (RLS, único por tenant e endpoint)
- [ ] T002 Domínio `business/notificacao`: `InscricaoPush`, repository, `InscricaoPushService`, `NotificacaoController`, regras em `SecurityConfig`
- [ ] T003 `BdoRecebidoPorEmail` publicado por `BdoService.criarAutomatico`; `NotificadorBdoNovo` + `EnviadorPush` (VAPID); `PushProperties`; `UsuarioConsultaService.idsDosMotoristasAtivos`
- [ ] T004 Testes da API (ver plan.md)
- [ ] T005 Infra: geração das chaves VAPID no `implantar.sh`, variáveis no compose e nos `.env.example`
- [ ] T006 App: `useAvisoBdoNovo`, `AvisoBdoNovo`, som, BDOs vistos, montado em `TelaMotorista`; textos pt/es/en
- [ ] T007 App: `sw-push.js`, `notificacoesPush`, controle na Conta, sair remove a inscrição
- [ ] T008 Validação na homologação
- [ ] T009 (pendente) Validar em celular real (Android e iPhone instalado na tela inicial)
