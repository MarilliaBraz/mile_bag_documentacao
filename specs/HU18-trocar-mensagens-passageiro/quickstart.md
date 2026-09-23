# Quickstart de Validação: HU18 — Trocar mensagens com o passageiro

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/mensagens-api.md](./contracts/mensagens-api.md) | **Modelo de dados**: [data-model.md](./data-model.md)

**Revisão de 2026-09-23**: passos de validação do WhatsApp trocados por Telegram (webhook + fluxo de `/start`) — ver `research.md`.

## Pré-requisitos

- Duas entregas de teste: (A) com e-mail do passageiro capturado; (B) sem e-mail.
- Bot de teste do Telegram criado via `@BotFather` (token de teste) e servidor de e-mail self-hosted configurados.

## Passos

1. Consultar `GET /api/v1/entregas/{entregaA}/mensagens` e confirmar `contatoDisponivel: { telegram: false, email: true }` (nenhum `/start` ainda) e `mensagens: []` (conversa nova).
2. Enviar `POST /api/v1/entregas/{entregaA}/mensagens` com um texto e confirmar `201`, com o e-mail entregue contendo o link de convite (`https://t.me/<bot>?start=<entregaA>`, FR-003a).
3. Simular o passageiro tocando no link (chamar o webhook de teste com `message.text = "/start <entregaA>"`) e confirmar que `GET .../mensagens` passa a mostrar `contatoDisponivel.telegram = true`.
4. Enviar uma nova `POST .../mensagens` e confirmar que desta vez o Telegram também é usado (`Mensagem` com `canal = TELEGRAM`), além do e-mail.
5. Simular uma resposta do passageiro por Telegram (webhook de teste, mensagem livre) e confirmar que aparece em `GET .../mensagens` com `autor = PASSAGEIRO`.
6. Simular uma resposta do passageiro por e-mail (enviar para o endereço `Reply-To` da entrega A) e confirmar que também aparece na mesma conversa.
7. Consultar `GET /api/v1/entregas/{entregaB}/mensagens` (sem e-mail) e confirmar `mensagens: []` com `contatoDisponivel: { telegram: false, email: false }`; tentar `POST .../mensagens` e confirmar `404` (Edge Case, FR-006/FR-007).
8. Iniciar a viagem da entrega A (`POST .../viagem/iniciar`, contrato de HU04) e confirmar que uma `Mensagem` automática (`tipoEvento: VIAGEM_INICIADA`) aparece na conversa.
9. Registrar os marcos "a caminho" e "chegada" (HU20) e o comprovante (HU06) da entrega A, confirmando uma `Mensagem` automática para cada um.
10. Para uma terceira entrega de teste (com e-mail), registrar uma ocorrência (HU07) e confirmar a `Mensagem` automática correspondente (`OCORRENCIA_REGISTRADA`).
11. Criar uma quarta entrega de teste (D) para o mesmo passageiro da entrega A (mesmo e-mail), vincular o Telegram dela também (`/start <entregaD>`) e, com A e D ambas em aberto, simular uma mensagem livre do passageiro (sem novo `/start`) — confirmar que o sistema sinaliza ambiguidade em vez de associar silenciosamente a uma das duas (Edge Case, `research.md` item 3).

## Resultado esperado

- Passos 1, 3, 7: `contatoDisponivel` reflete corretamente o estado de cada entrega, incluindo a transição de `telegram: false` para `true` após o `/start` (SC-002).
- Passos 2, 4–6: mensagens manuais e respostas do passageiro aparecem na mesma conversa, em ambos os canais, incluindo o convite por e-mail antes do vínculo existir (SC-001, SC-004).
- Passo 7: envio bloqueado quando não há contato, com o aviso correto (FR-006, FR-007).
- Passos 8–10: as cinco transições de FR-005 geram notificação automática (SC-003).
- Passo 11: ambiguidade de associação sinalizada corretamente, não silenciosamente resolvida (SC-004).
