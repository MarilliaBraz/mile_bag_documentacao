# Contrato de API: pendências de contato do BDO (HU28)

Campo novo `pendenciasContato: ("ENDERECO_AUSENTE" | "ENDERECO_SEM_NUMERO" | "TELEFONE_AUSENTE" | "TELEFONE_INVALIDO")[]` — lista vazia quando o BDO está completo. Calculado na leitura (não persistido); nunca bloqueia nenhuma operação (RN15).

Acrescentado em:

- `POST /api/v1/bdos` e `PATCH /api/v1/bdos/{id}/conferencia` (HU01) — `BdoResponse`.
- `GET /api/v1/motorista/bdos-disponiveis` (HU19) — cada item de `bdos`.
- `GET /api/v1/entregas/{entregaId}/detalhe` (HU19).

Regra: endereço ausente/em branco → `ENDERECO_AUSENTE`; endereço sem nenhum dígito e sem "S/N" → `ENDERECO_SEM_NUMERO`; telefone ausente/em branco → `TELEFONE_AUSENTE`; telefone com menos de 10 ou mais de 13 dígitos (ignorando pontuação) → `TELEFONE_INVALIDO`.
