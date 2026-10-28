# Tasks: HU31 — Acompanhar a bagagem em tempo real

- [x] T001 `V38__acompanhamento_entrega.sql`: `link_acompanhamento` (sem RLS, `trajeto_id` único) e colunas de posição em `trajeto` com `CHECK`
- [x] T002 `LinkAcompanhamento` + repository e `AcompanhamentoViagem` (em `business/viagem`); domínio `business/acompanhamento` só de leitura (`AcompanhamentoService`)
- [x] T003 `ViagemService`: criar o link ao iniciar; `registrarPosicao`; zerar a posição ao encerrar a tentativa (comprovante, ocorrência, encerrar)
- [x] T004 `MensagemService`: link no texto de `VIAGEM_INICIADA`; e-mail aos administradores em `AcompanhamentoViagem`
- [x] T005 Controllers (`AcompanhamentoController`, `PosicaoMotoristaController`) e regras em `SecurityConfig`
- [x] T006 Testes da API (ver plan.md): 256 testes, nenhuma falha
- [x] T007 App: `useCompartilharPosicao` + marca `viagemEmAndamento`, montado em `TelaMotorista`
- [x] T008 App: `features/acompanhamento` (página pública), rota `/acompanhar/:codigo`, textos pt/es/en
- [x] T009 Validação na homologação (2026-10-28, Playwright, motorista e passageiro em navegadores separados): link criado ao iniciar e enviado no aviso ao passageiro (Telegram enviado; e-mail registrado com o link, mas falhou porque o SMTP está desligado em homologação, como em todo o histórico); página mostra empresa, BDO, etapa e hora; dois deslocamentos do motorista chegaram ao banco e à página em até 15 s, com o marcador dentro do mapa; "a caminho" refletido; ocorrência apagou a posição e a página passou a "não entregue" sem mapa; nova tentativa gerou link novo e o antigo continuou "não entregue"; link inexistente → "Link de acompanhamento inválido"
- [ ] T010 (pendente) Validar em celular real (GPS em movimento, Telegram real), o e-mail com o SMTP ligado e o aviso aos administradores com login em e-mail (a empresa de teste usa login simples)
