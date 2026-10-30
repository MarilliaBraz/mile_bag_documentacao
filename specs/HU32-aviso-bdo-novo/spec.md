# Feature Specification: HU32 — Ser avisado com som quando chega uma bagagem nova

**Feature Branch**: `feature/HU32-aviso-bdo-novo`

**Created**: 2026-10-28

**Status**: Implementada

**Origem**: sessão de trabalho de 2026-10-28, a pedido da administração/product owner. HU em `../../HUs/motorista/HU32-aviso-bdo-novo.md`. Requisitos: RF25, RD18, RI20.

## User Scenarios & Testing

### User Story 1 - Aviso com o aplicativo aberto (Priority: P1)

1. **Given** o motorista com o app aberto em qualquer tela, **When** um BDO chega pelo e-mail da empresa, **Then** em até 30 s (ou na hora, se o aparelho tem notificações ativadas) toca um sinal sonoro curto, o aparelho vibra e aparece "Nova bagagem para retirar no aeroporto · BDO X" com "Ver" (abre o painel) e "Fechar".
2. **Given** dois BDOs novos ao mesmo tempo, **Then** um único aviso diz "2 bagagens novas para retirar no aeroporto".
3. **Given** um BDO já avisado neste aparelho, **Then** ele não avisa de novo (nem ao reabrir o app).
4. **Given** o primeiro uso do app no aparelho, **Then** os BDOs que já estavam disponíveis não disparam aviso; só os que chegarem depois.
5. **Given** BDO por fotografia ou entrega reaberta na lista de disponíveis, **Then** não há aviso.

### User Story 2 - Aviso com o aplicativo fechado (Priority: P1)

1. **Given** o motorista na Conta, **When** toca "Ativar avisos com o app fechado" e permite notificações, **Then** o aparelho fica inscrito (RD18) e a Conta mostra "Ativados".
2. **Given** o aparelho inscrito e o app fechado, **When** um BDO chega por e-mail, **Then** chega uma notificação do sistema "Nova bagagem para retirar no aeroporto" / "BDO X chegou por e-mail e está disponível para assumir.", com som e vibração do aparelho; tocar nela abre o app no painel.
3. **Given** a permissão bloqueada no navegador, **Then** a Conta mostra "Bloqueados" e como liberar nas configurações do navegador.
4. **Given** o navegador sem suporte a push (ou iPhone fora da tela inicial), **Then** a Conta mostra "Indisponível neste aparelho"; o aviso com o app aberto continua valendo.
5. **Given** o motorista desativa ou sai da conta, **Then** a inscrição do aparelho é removida.
6. **Given** o serviço de push responde que a inscrição não existe mais (404/410), **Then** a API a remove.

### Edge Cases

- Push desligado no ambiente (sem chaves VAPID): a API responde 204 na chave pública, a Conta mostra "Indisponível" e o aviso com o app aberto continua por consulta periódica.
- Motorista desativado (HU23) deixa de receber notificações, mesmo com inscrição.
- Falha ao enviar para um aparelho não impede o registro do BDO nem o envio para os outros.
- O mesmo navegador usado por duas contas do mesmo tenant: a inscrição passa para a conta que se inscreveu por último.

## Requirements

- **FR-001**: V39 — `inscricao_push` (RLS por tenant; `usuario_id`, `endpoint`, chaves `p256dh` e `auth`; único por tenant e endpoint).
- **FR-002**: `BdoService.criarAutomatico` publica `BdoRecebidoPorEmail`; `NotificadorBdoNovo` (domínio `notificacao`) escuta depois do commit e envia o push às inscrições dos motoristas ativos do tenant.
- **FR-003**: envio Web Push com VAPID (`nl.martijndwars:web-push`); chaves por ambiente em `MILEBAG_PUSH_CHAVE_PUBLICA`/`MILEBAG_PUSH_CHAVE_PRIVADA`, geradas pelo `implantar.sh` na 1ª implantação; sem chaves, o push fica desligado.
- **FR-004**: endpoints em `contracts/notificacoes-api.md`, restritos ao motorista.
- **FR-005**: app — aviso em todas as telas do motorista (`TelaMotorista`), consulta a cada 30 s com o app visível e na hora ao receber o push; som gerado no aparelho (Web Audio), sem arquivo; service worker com `push` e `notificationclick`; controle na Conta; sair da conta remove a inscrição.

## Assumptions

- A consulta de 30 s reaproveita `GET /api/v1/motorista/bdos-disponiveis` (HU19), que já traz `origem` e `reaberta`.
- O navegador só toca som depois de algum toque do usuário na página; como o motorista sempre entrou pelo login, isso já aconteceu na sessão. Se o navegador bloquear, ficam o aviso na tela e a vibração.
- Os textos da notificação com o app fechado saem da API em português (como as mensagens ao passageiro).
