# Tasks: HU30 — Acionar alerta de emergência

- [x] T001 `V34__criar_tabela_alerta_emergencia.sql` (RLS, `CHECK`, índice único parcial)
- [x] T002 `AlertaEmergencia` (+ `StatusAlertaEmergencia`), repository com `travarPorMotorista`, `AlertaEmergenciaService`, `AlertaEmergenciaController`, regras em `SecurityConfig`
- [x] T003 `NotificadorEmergencia` (e-mail aos administradores, fuso `milebag.fuso-horario`, link OSM) e `UsuarioConsultaService`
- [x] T004 Testes: `AlertaEmergenciaServiceTest` (6), `NotificadorEmergenciaTest` (4), `AlertaEmergenciaTabelaTest` (Testcontainers: um aberto por motorista, isolamento entre tenants como papel sem superusuário)
- [x] T005 Front-end motorista: ícone no cabeçalho de `TelaMotorista`, `TelaEmergencia` (190, envio com posição, confirmação, cancelamento, aviso offline)
- [x] T006 Front-end back-office: `TelaEmergencias` (abertos e histórico, atender com observação), `AvisoEmergenciasAbertas` (faixa em todas as telas), item "Emergências" no menu
- [x] T007 Validação contra API, PostgreSQL e SMTP falso local (2026-10-22): alerta com posição real do navegador; e-mail recebido pelo administrador com link do mapa; segundo acionamento → 200 sem duplicar; motorista listando → 403; faixa no back-office; atendido com observação → histórico
- [ ] T008 (pendente) Validar em celular real (permissão de localização, `tel:190`) e com o servidor de e-mail self-hosted (HU18)
