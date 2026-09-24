# Contrato de API — Ocorrência

**Feature**: [../spec.md](../spec.md)

## `GET /api/v1/configuracoes/motivos-ocorrencia`

Lista o catálogo de motivos de ocorrência ativos do tenant, para preenchimento da tela de registro.

**Nota (atualizado na regeneração da HU11):** este endpoint pertence ao
CRUD completo do catálogo, implementado em `business/configuracao` pela
HU11 — não tem controller próprio nesta HU (que só o consome). O tenant
vem da claim do JWT, não mais de path variable; por isso não é
`/api/v1/tenants/{tenantId}/...`. O campo do rótulo também foi renomeado
de `nome` para `descricao` (migration V17), para ficar consistente com o
resto do cadastro de configurações do tenant.

**Response 200 OK**:
```
[
  { "id": "<id>", "descricao": "Ausência do recebedor" },
  { "id": "<id>", "descricao": "Endereço não localizado" }
]
```

## `POST /api/v1/entregas/{entregaId}/ocorrencias`

Registra uma ocorrência para a entrega e reabre o BDO correspondente.

**Request**:
- `entregaId` (path).
- Body: `{ "motivoOcorrenciaId": "<id>", "descricaoAdicional": "<texto opcional>", "idLocal": "<id gerado no dispositivo, para sincronização offline>" }`

**Response 201 Created**:
```
{
  "id": "<id da ocorrência>",
  "entregaId": "<entregaId>",
  "motivoOcorrenciaId": "<id>",
  "dataHora": "<timestamp>",
  "entregaStatus": "REABERTA"
}
```

**Response 200 OK** — reenvio com o mesmo `idLocal` (sincronização offline repetida): devolve o registro que já existe, no mesmo formato, **sem criar outro** (o 201 vale só para o registro novo).

**Erros**:
- `404 Not Found` — `entregaId` inexistente, ou `motivoOcorrenciaId` não pertence ao catálogo do tenant da entrega.
- `409 Conflict` — a entrega já está encerrada com comprovante de entrega (FR-003).

## `GET /api/v1/entregas/{entregaId}/ocorrencias`

Lista o histórico de ocorrências de uma entrega, em ordem cronológica (FR-004).

**Response 200 OK**: array de objetos no mesmo formato do `POST` acima.
