# Contrato de API: Notificações do aparelho (HU32)

Todos restritos ao perfil **motorista**.

## `GET /api/v1/notificacoes/chave-publica`

- **200** `{ "chavePublica": "<VAPID, base64url>" }` — usada pelo navegador em `pushManager.subscribe`.
- **204**: push desligado no ambiente (sem chaves); o app mostra "Indisponível neste aparelho".

## `POST /api/v1/notificacoes/inscricoes`

- **Request**: `{ "endpoint": "https://...", "chaves": { "p256dh": "...", "auth": "..." } }` (o `PushSubscription.toJSON()` do navegador, com `keys` renomeado para `chaves`).
- **204**: inscrição criada, ou a do mesmo endpoint passada para esta conta.
- **400**: endpoint que não é `https://` ou chaves ausentes.

## `POST /api/v1/notificacoes/inscricoes/remover`

- **Request**: `{ "endpoint": "https://..." }`. **204** sempre (remover o que não existe não é erro).

## Notificação enviada (payload do push)

```json
{ "titulo": "Nova bagagem para retirar no aeroporto", "corpo": "BDO GYNLA12342 chegou por e-mail e está disponível para assumir.", "url": "/motorista", "bdoId": "..." }
```
