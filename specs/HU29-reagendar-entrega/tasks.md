# Tasks: HU29 — Reagendar a entrega com o passageiro

- [x] T001 `V33__reagendamento_de_entrega.sql` (colunas, `CHECK`s, `tipo_evento`, seed de desenvolvimento)
- [x] T002 `MotivoOcorrencia.reagendamento`; `POST /configuracoes/motivos-ocorrencia` aceita `reagendamento`; `MotivoOcorrenciaResponse.reagendamento`
- [x] T003 `JanelaReagendamento`; janela em `Ocorrencia`, `Entrega`, `RegistrarOcorrenciaRequest`, `OcorrenciaResponse` e `PayloadOcorrenciaRegistrada` (HU08); validação em `OcorrenciaService`
- [x] T004 Aviso ao passageiro `REAGENDAMENTO_REGISTRADO` com a janela no fuso `milebag.fuso-horario`
- [x] T005 Correção: entrega reaberta volta à lista de disponíveis (`BdoRepository.findDisponiveisParaAutoatribuicao`); `reaberta` e `janelaReagendamento` nas respostas do painel
- [x] T006 Testes: 4 novos em `OcorrenciaServiceTest`, 1 em `EntregaServiceTest`, 1 em `MensagemServiceTest`, 1 em `BdosDisponiveisServiceTest`; `BdosDisponiveisConsultaTest` (Testcontainers, PostgreSQL real): entrega reaberta volta à lista, atribuída e bagagem carona não, `CHECK` da janela recusa janela invertida
- [x] T007 Front-end: campos de janela na ocorrência (validação de fim > início e "já passou"), janela na lista de disponíveis/painel/detalhe/histórico, selo "Nova tentativa", motivo de reagendamento no back-office (HU11); textos corrigidos ("volta para a lista de disponíveis", não "de pendentes")
- [x] T008 Validação contra API, PostgreSQL e um SMTP falso local (2026-10-22): motivo criado pelo back-office; janela invertida bloqueada no app; reagendamento registrado → entrega na lista de disponíveis com "Nova tentativa" e a janela → reassumida com a janela no painel; e-mail ao passageiro recebido com a janela. A validação encontrou um erro de texto ("reagendada para em 23/10") — corrigido
- [ ] T009 (pendente) Validar o envio pelo Telegram (bot real não provisionado) e o registro offline com sincronização em aparelho real
