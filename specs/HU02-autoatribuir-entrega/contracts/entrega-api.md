# Contrato de API: Entrega — Autoatribuição (HU02)

**Feature**: [../spec.md](../spec.md)

## `POST /api/v1/entregas/{bdoId}/autoatribuir`

Atribui ao motorista autenticado a responsabilidade pela entrega referente ao BDO informado — de qualquer origem (`FOTO_MANUAL` ou `EMAIL_AUTOMATICO`).

- **Request**: sem corpo — o motorista responsável é sempre o usuário autenticado (JWT).
- **Response 201**: Entrega criada/atualizada com `motoristaResponsavel` preenchido e `status = ATRIBUIDA`.
- **Erros**:
  - `404` — BDO não encontrado, não confirmado, ou não pertence ao tenant do usuário autenticado.
  - `409` — entrega já possui um motorista responsável (Edge Case de dupla atribuição), ou o BDO já está vinculado como bagagem carona de outra entrega (HU05). `GET /bdos-disponiveis` também não lista BDOs vinculados como carona.

## `GET /api/v1/entregas?motorista=me&status=EM_ANDAMENTO`

Lista as entregas autoatribuídas ao motorista autenticado que ainda estão em andamento (valor do enum `EntregaStatus`, ver `../data-model.md`).

- **Nota**: o valor `EM_ANDAMENTO` só passa a ser produzido depois que HU04 (congelamento da viagem) estiver implementada; até lá, este filtro não retorna resultados.
- **Response 200**: lista de entregas com dados resumidos do BDO associado.

## Processo assíncrono: recebimento automático do BDO por e-mail (RF21)

Não é um endpoint HTTP — é um processo em segundo plano (`BdoEmailListener`, ver `../plan.md` e `../research.md`) que consulta, via IMAP, a caixa de entrada dedicada de cada tenant e cria BDOs automaticamente. Documentado aqui porque, junto com `POST /api/v1/entregas/{bdoId}/autoatribuir` acima, completa o contrato funcional desta HU.

- **Gatilho**: chegada de um novo e-mail na caixa de entrada do tenant (`bdo-{tenantId}@recebimento.<domínio-da-plataforma>`).
- **Efeito em caso de sucesso**: cria um BDO com `origem = EMAIL_AUTOMATICO`, `statusConferencia = confirmado`, disponível em seguida para `POST /api/v1/entregas/{bdoId}/autoatribuir` como qualquer outro BDO confirmado. A lista de BDOs disponíveis exibida ao motorista é responsabilidade de HU19 (`GET /api/v1/motorista/bdos-disponiveis`, ver `../../HU19-visualizar-painel-entregas-dia/contracts/painel-api.md`).
- **Efeito em caso de falha de reconhecimento**: nenhum BDO é criado; o e-mail é sinalizado para tratamento manual (Edge Case do `spec.md` desta HU).
- **Isolamento**: cada caixa de entrada pertence a exatamente um tenant; o BDO criado herda o `tenantId` da caixa de entrada que o recebeu (RNF01).
