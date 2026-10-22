# Contrato de API: Alerta de emergência (HU30)

`AlertaEmergenciaResponse`: `{ id, motoristaId, motoristaNome, entregaId?, latitude?, longitude?, dataHora, status: "ABERTO" | "CANCELADO" | "ATENDIDO", observacao?, encerradoEm?, novo }`.

## `POST /api/v1/emergencias` — motorista
- **Request** (opcional): `{ latitude?, longitude? }` — as duas juntas, dentro dos limites do globo (**400** caso contrário). Sem corpo ou sem coordenadas, o alerta é registrado sem posição.
- **201**: alerta novo (`novo = true`), administradores avisados por e-mail. **200**: o motorista já tinha um alerta `ABERTO` — o mesmo é devolvido (`novo = false`), sem novo aviso.

## `GET /api/v1/emergencias/minha` — motorista
**200** com o alerta `ABERTO` do motorista; **204** se não houver.

## `POST /api/v1/emergencias/{id}/cancelar` — motorista
**200** `CANCELADO`. **403**: alerta de outro motorista. **404**: inexistente ou de outro tenant. **409**: já encerrado.

## `GET /api/v1/emergencias[?status=ABERTO]` — administrador do tenant
Sem `status`: os 100 mais recentes, mais recentes primeiro. Com `status`: os daquela situação, mais antigos primeiro.

## `POST /api/v1/emergencias/{id}/atender` — administrador do tenant
- **Request** (opcional): `{ observacao? }`. **200** `ATENDIDO`, com autoria e `encerradoEm`. **404**, **409** como acima.
