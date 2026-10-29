# Contrato: encaminhamento para entrega (HU37)

## Plataforma (`ADMINISTRADOR_PLATAFORMA`)

### `GET /api/v1/plataforma/companhias-aereas/{id}/parceiras`

```json
[
  { "id": "uuid", "nome": "Entregas Rápidas", "identificador": "entregas-rapidas", "parceira": true },
  { "id": "uuid", "nome": "Leva e Traz", "identificador": "leva-e-traz", "parceira": false }
]
```

Todas as empresas de entrega, por nome. `404` se `{id}` não for uma companhia aérea.

### `PUT /api/v1/plataforma/companhias-aereas/{id}/parceiras`

Corpo: `{ "empresas": ["uuid", "uuid"] }`, que substitui o conjunto. Responde a lista do `GET`. `400` se algum `id` não for empresa de entrega.

## Companhia (`ADMINISTRADOR_COMPANHIA`, `FUNCIONARIO_COMPANHIA`)

### `GET /api/v1/companhia/empresas-entrega`

`[{ "id": "uuid", "nome": "Entregas Rápidas" }]`: só as parceiras da companhia do token.

### `POST /api/v1/companhia/bagagens/{id}/encaminhamento`

```json
{
  "empresaId": "uuid",
  "numeroProcesso": "GRUZZ12345",
  "passageiroNome": "SILVA/MARIA",
  "endereco": "Rua das Flores, 100, São Paulo/SP",
  "telefone": "+55 11 99999-0000",
  "email": "maria@exemplo.com"
}
```

`201` com a bagagem (`BagagemEncontradaResponse`) já com `encaminhamento`. Erros: `400` (campo obrigatório, formato, empresa não parceira), `404` (bagagem de outra companhia), `409` (rascunho ou já encaminhada).

### `DELETE /api/v1/companhia/bagagens/{id}/encaminhamento`

`204`. `404` sem encaminhamento ativo; `409` se a entrega já tem motorista.

### `encaminhamento` em `BagagemEncontradaResponse`

```json
"encaminhamento": {
  "empresa": "Entregas Rápidas",
  "numeroProcesso": "GRUZZ12345",
  "passageiroNome": "SILVA/MARIA",
  "endereco": "Rua das Flores, 100, São Paulo/SP",
  "etapa": "AGUARDANDO_MOTORISTA",
  "encaminhadoPor": "Ana Souza",
  "encaminhadoEm": "2026-10-29T18:00:00Z",
  "atualizadoEm": "2026-10-29T18:00:00Z"
}
```

`etapa`: `AGUARDANDO_MOTORISTA`, `MOTORISTA_DESIGNADO`, `A_CAMINHO`, `ENTREGUE`, `NAO_ENTREGUE`. Só o encaminhamento ativo aparece; o cancelado some da resposta. A consulta da HU36 (`/consulta`) traz o mesmo campo, e o CSV ganha as colunas "Empresa de entrega", "Processo" e "Etapa da entrega".

## BDO na empresa

`origem: "COMPANHIA_AEREA"`, `statusConferencia: "CONFIRMADO"`, `numero` = processo, `companhiaAerea` = "Nome (IATA)", `etiquetaBagagem` = número da etiqueta ou código SID. Entra na lista de BDOs disponíveis como os recebidos por e-mail.
