# Quickstart de Validação: HU18 — Trocar mensagens com o passageiro

**Feature**: [spec.md](./spec.md) | **Contratos**: [contracts/mensagens-api.md](./contracts/mensagens-api.md) | **Modelo de dados**: [data-model.md](./data-model.md)

## Pré-requisitos

- Três entregas de teste: (A) com telefone e e-mail do passageiro capturados; (B) só com telefone; (C) sem nenhum dos dois.
- Ambiente de teste da WhatsApp Cloud API (número de teste da Meta) e do servidor de e-mail self-hosted configurados.

## Passos

1. Consultar `GET /api/v1/entregas/{entregaA}/mensagens` e confirmar `contatoDisponivel: { whatsapp: true, email: true }` e `mensagens: []` (conversa nova).
2. Enviar `POST /api/v1/entregas/{entregaA}/mensagens` com um texto e confirmar `201`, com `canal` refletindo que foi enviada pelos dois (ou registrar duas `Mensagem`, uma por canal — conforme a implementação de FR-003).
3. Simular uma resposta do passageiro por WhatsApp (webhook de teste) e confirmar que a mensagem aparece em `GET .../mensagens` com `autor = PASSAGEIRO`.
4. Simular uma resposta do passageiro por e-mail (enviar para o endereço `Reply-To` da entrega A) e confirmar que também aparece na mesma conversa.
5. Consultar `GET /api/v1/entregas/{entregaB}/mensagens` (só telefone) e confirmar `contatoDisponivel: { whatsapp: true, email: false }`.
6. Consultar `GET /api/v1/entregas/{entregaC}/mensagens` (sem contato) e confirmar `mensagens: []` com ambos os campos de `contatoDisponivel` em `false`; tentar `POST .../mensagens` e confirmar `404` (Edge Case, FR-007).
7. Iniciar a viagem da entrega A (`POST .../viagem/iniciar`, contrato de HU04) e confirmar que uma `Mensagem` automática (`tipoEvento: VIAGEM_INICIADA`) aparece na conversa.
8. Registrar os marcos "a caminho" e "chegada" (HU20) e o comprovante (HU06) da entrega A, confirmando uma `Mensagem` automática para cada um.
9. Para uma quarta entrega de teste, registrar uma ocorrência (HU07) e confirmar a `Mensagem` automática correspondente (`OCORRENCIA_REGISTRADA`).
10. Simular o envio de uma notificação automática mais de 24h depois da última mensagem do passageiro e confirmar que o sistema usa um template pré-aprovado, não texto livre (FR-008).

## Resultado esperado

- Passos 1, 5, 6: `contatoDisponivel` reflete corretamente os dados de cada entrega (SC-002).
- Passos 2–4: mensagens manuais e respostas do passageiro aparecem na mesma conversa, em ambos os canais (SC-001, SC-004).
- Passo 6: envio bloqueado quando não há contato, com o aviso correto (FR-006, FR-007).
- Passos 7–9: as cinco transições de FR-005 geram notificação automática (SC-003).
- Passo 10: uso correto de template fora da janela de 24h (FR-008).
