# Implementation Plan: HU32 — Ser avisado com som quando chega uma bagagem nova

**Branch**: `feature/HU32-aviso-bdo-novo` (mile_bag_api, mile_bag_app, mile_bag_infra, mile_bag_documentacao) | **Spec**: `spec.md`

## Resumo

Dois caminhos para o mesmo aviso: com o app aberto, uma consulta periódica (30 s) à lista de BDOs disponíveis descobre os novos e toca o som; com o app fechado, a API envia uma notificação Web Push aos aparelhos inscritos. O push, quando chega com o app aberto, só antecipa a consulta.

## API (`mile_bag_api`)

| Peça | Onde | O que faz |
|---|---|---|
| `V39__inscricao_push.sql` | `db/migration` | Tabela `inscricao_push` com RLS |
| `BdoRecebidoPorEmail` | `business/bdo/model` | Evento publicado por `BdoService.criarAutomatico` |
| `InscricaoPush`, repository, `InscricaoPushService` | `business/notificacao` | Inscrever (substitui a do mesmo endpoint), remover, listar dos motoristas ativos |
| `NotificadorBdoNovo` | `business/notificacao/service` | `@TransactionalEventListener(AFTER_COMMIT)` + nova transação: envia o push; remove inscrições com 404/410 |
| `EnviadorPush` | `business/notificacao/service` | Envolve `nl.martijndwars:web-push` (VAPID, BouncyCastle) |
| `PushProperties` | `core/config` | `milebag.push.chave-publica`, `chave-privada`, `assunto` |
| `NotificacaoController` | `business/notificacao/controller` | Contrato em `contracts/notificacoes-api.md` |
| `UsuarioConsultaService` | `business/tenant/service` | `idsDosMotoristasAtivos()` |

## Infraestrutura (`mile_bag_infra`)

- `implantar.sh`: gera o par VAPID (P-256, com `openssl`) na 1ª implantação, se `MILEBAG_PUSH_CHAVE_PRIVADA` estiver vazia — mesmo padrão das senhas e do segredo do JWT.
- `ambientes/*.env.example` e `docker-compose.yml`: as duas variáveis repassadas à API.

## App (`mile_bag_app`)

| Peça | Onde | O que faz |
|---|---|---|
| `useAvisoBdoNovo` + `AvisoBdoNovo` | `shared/hooks`, `shared/components` | Em `TelaMotorista`: consulta a cada 30 s (visível), compara com os BDOs já vistos neste aparelho, toca o som, vibra e mostra o aviso |
| `bdosVistos` | `shared/utils` | Conjunto de BDOs já avisados (localStorage), com limite de tamanho |
| `som` | `shared/utils` | Sinal sonoro gerado com Web Audio (sem arquivo) |
| `notificacoesPush` | `shared/services` | Estado, ativar (permissão + `subscribe` + POST), desativar |
| `public/sw-push.js` | — | Importado pelo service worker gerado (`workbox.importScripts`): `push` mostra a notificação ou avisa a janela aberta; `notificationclick` abre o painel |
| Conta do motorista | `features/motorista/conta` | Controle "Avisos de bagagem nova com o app fechado" |
| Sair | `shared/components/BotaoSair` | Remove a inscrição do aparelho antes de sair |

## Testes

- API: `InscricaoPushServiceTest`, `NotificadorBdoNovoTest` (só motoristas ativos, 410 remove, falha não interrompe os demais, sem chaves não envia), `BdoServiceTest` (evento só na via por e-mail).
- App: `tsc`, build, lint.
- Homologação: BDO novo (pelo mesmo caminho do e-mail) com o app aberto → aviso e som; com a página fechada → notificação do Chrome; Conta ativa/desativa.
