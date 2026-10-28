# Implementation Plan: HU31 — Acompanhar a bagagem em tempo real

**Branch**: `feature/HU31-acompanhar-bagagem` (mile_bag_api, mile_bag_app, mile_bag_documentacao) | **Spec**: `spec.md`

## Resumo

O início da viagem cria um link com código aleatório para a tentativa e o envia ao passageiro (no aviso automático já existente, e-mail e Telegram) e aos administradores (e-mail). O app do motorista envia a posição a cada 15 s enquanto há viagem em andamento e o app está visível; a API guarda só a última na tentativa. Uma página pública do app consulta a tentativa pelo código a cada 15 s.

## API (`mile_bag_api`)

| Peça | Onde | O que faz |
|---|---|---|
| `V38__acompanhamento_entrega.sql` | `db/migration` | `link_acompanhamento` (sem RLS, ver spec FR-001) e as colunas de posição em `trajeto` |
| `LinkAcompanhamento`, repository | `business/acompanhamento/model`, `repository` | Entidade do link; `findByCodigo`, `findByTrajetoId` |
| `AcompanhamentoService` | `business/acompanhamento/service` | `criarParaTentativa(trajeto)`, `consultarPublico(codigo)` (resolve o tenant pelo link, define o `TenantContext` e monta a resposta com RLS), `urlDoLink(codigo)` |
| `NotificadorAcompanhamento` | `business/acompanhamento/service` | E-mail aos administradores com o link (padrão de `NotificadorEmergencia`) |
| `AcompanhamentoController` | `business/acompanhamento/controller` | `GET /api/v1/acompanhamento/{codigo}` e `/logotipo` (públicos) |
| `PosicaoMotoristaController` | `business/viagem/controller` | `POST /api/v1/motorista/posicao` → `ViagemService.registrarPosicao` |
| `ViagemService` | `business/viagem/service` | `iniciar`: cria o link antes do aviso; `registrarPosicao`; zera a posição ao encerrar a tentativa (comprovante, ocorrência, encerrar) |
| `MensagemService` | `business/mensagem/service` | `VIAGEM_INICIADA` acrescenta "Acompanhe sua bagagem: <url>" quando há link |
| `SecurityConfig` | `core/config/security` | `/api/v1/acompanhamento/**` público; `/api/v1/motorista/posicao` motorista |

A URL do link usa a mesma base pública dos e-mails de convite e de senha (`milebag.convite.url-base`, `MILEBAG_URL_PUBLICA`).

**Dependência entre domínios**: `viagem` chama `acompanhamento` (criar link) e `acompanhamento` lê `viagem`, `entrega`, `bdo`, `rota` e `configuracao` por services, nunca por repositories de outro domínio (CONVENTIONS §2.1).

## App (`mile_bag_app`)

| Peça | Onde | O que faz |
|---|---|---|
| `useCompartilharPosicao` | `shared/hooks` | Montado em `TelaMotorista`; com viagem em andamento, lê o GPS e chama `POST /motorista/posicao` a cada 15 s via `useIntervaloEmPrimeiroPlano`; para com `rastreando = false`; não enfileira offline |
| `viagemEmAndamento` | `shared/utils` | Marca local (por aparelho) ligada ao iniciar a viagem ou ao ver entrega em andamento no painel, desligada com `rastreando = false` — evita ler o GPS sem viagem |
| `features/acompanhamento` | `components/TelaAcompanhamento`, `services/acompanhamentoService`, `types`, `index.ts` | Página pública com mapa Leaflet (posição + destino), etapa, aviso de posição desatualizada e estados finais |
| `App.tsx` | — | Rota pública `/acompanhar/:codigo` |
| Textos | `shared/utils/i18n/textos/{pt,es,en}` | Textos da página (o build falha se faltar algum) |

## Testes

- API: `AcompanhamentoServiceTest` (criação por tentativa, resposta sem posição após encerrar, código inválido → 404, nova tentativa → novo link), `ViagemServiceTest` (posição só na tentativa do próprio motorista, `rastreando = false` sem viagem), `MensagemServiceTest` (link no texto de `VIAGEM_INICIADA`), `NotificadorAcompanhamentoTest`, `GlobalExceptionHandler` já cobre o código malformado.
- App: `tsc`, build, lint.
- Homologação: iniciar viagem com o motorista de teste, abrir o link recebido no e-mail de desenvolvimento (`@milebag.local`), ver a posição mudar, registrar comprovante e ver "Entregue".
