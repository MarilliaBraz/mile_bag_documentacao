# Tasks: HU31 — Acompanhar a bagagem em tempo real

- [ ] T001 `V38__acompanhamento_entrega.sql`: `link_acompanhamento` (sem RLS, `trajeto_id` único) e colunas de posição em `trajeto` com `CHECK`
- [ ] T002 Domínio `business/acompanhamento`: `LinkAcompanhamento`, repository, `AcompanhamentoService` (criar, consultar público com `TenantContext`, URL)
- [ ] T003 `ViagemService`: criar o link ao iniciar; `registrarPosicao`; zerar a posição ao encerrar a tentativa (comprovante, ocorrência, encerrar)
- [ ] T004 `MensagemService`: link no texto de `VIAGEM_INICIADA`; `NotificadorAcompanhamento` (e-mail aos administradores)
- [ ] T005 Controllers (`AcompanhamentoController`, `PosicaoMotoristaController`) e regras em `SecurityConfig`
- [ ] T006 Testes da API (ver plan.md)
- [ ] T007 App: `useCompartilharPosicao` + marca `viagemEmAndamento`, montado em `TelaMotorista`
- [ ] T008 App: `features/acompanhamento` (página pública), rota `/acompanhar/:codigo`, textos pt/es/en
- [ ] T009 Validação na homologação (e-mail de desenvolvimento, posição mudando, estados finais, link inválido)
- [ ] T010 (pendente) Validar em celular real (GPS em movimento, Telegram real)
