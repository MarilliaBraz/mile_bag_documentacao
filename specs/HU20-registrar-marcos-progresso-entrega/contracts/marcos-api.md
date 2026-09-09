# Contrato de API: Marcos de Progresso (HU20)

**Feature**: [../spec.md](../spec.md)

Esta HU **não introduz endpoint novo**. Reaproveita integralmente `POST /api/v1/entregas/{entregaId}/viagem/checkpoints`, já definido em `../HU04-iniciar-viagem-rota-congelada/contracts/viagem-api.md`:

- **Request**: `{ "tipo": "a_caminho" | "chegada", "lat"?: number, "lng"?: number }`
- **Response 201**: `CheckpointGps` criado.
- **Erros**: `404` (entrega sem trajeto em execução), `409` (trajeto já encerrado) — ver contrato de HU04 para o comportamento completo.

## Efeito colateral desta HU (não um novo endpoint): notificação automática

Quando o `tipo` do checkpoint registrado é `a_caminho` ou `chegada`, o servidor MUST chamar internamente `MensagemService.notificarAutomatica(entregaId, tipoEvento)` (interface de HU18) antes de responder `201`. Essa chamada:

- **Não bloqueia nem falha o registro do checkpoint** se não houver contato de passageiro disponível (RD02) — nesse caso, é um no-op silencioso.
- **Não está disponível nesta HU sozinha** enquanto `MensagemService` (HU18) não estiver implementado — ver `research.md`, item 2, e `tasks.md` para como isso é tratado sem bloquear o restante da HU.

## `GET /api/v1/motorista/painel-entregas`

Já definido em `../HU19-visualizar-painel-entregas-dia/contracts/painel-api.md` — esta HU passa a preencher o campo `marcoMaisRecente` da resposta desse endpoint (dependência cruzada, ver `../HU19-visualizar-painel-entregas-dia/tasks.md` T014).
