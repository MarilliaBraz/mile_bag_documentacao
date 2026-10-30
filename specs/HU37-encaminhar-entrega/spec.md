# Feature Specification: HU37 — Encaminhar a bagagem encontrada para entrega

**Feature Branch**: `feature/HU37-encaminhar-entrega`
**Created**: 2026-10-29
**Status**: Draft
**Input**: HU37 (`HUs/companhia-aerea/HU37-encaminhar-bagagem-para-entrega.md`), RF30, RD23, RI24

## User Scenarios & Testing

### User Story 1 - Empresas parceiras (Priority: P1)

1. **Given** o administrador da plataforma, **When** abre "Empresas parceiras" de uma companhia, **Then** vê todas as empresas de entrega com as parceiras marcadas e salva a nova seleção.
2. **Given** uma empresa que não é de entrega (ou outra companhia) na seleção, **Then** **400**.
3. **Given** a companhia, **When** pede as suas parceiras, **Then** recebe só o `id` e o nome delas.

### User Story 2 - Encaminhar (Priority: P1)

1. **Given** uma bagagem `REGISTRADA` sem encaminhamento ativo, **When** encaminho para uma parceira com processo, passageiro e endereço, **Then** **201**: um BDO `CONFIRMADO` com origem `COMPANHIA_AEREA` nasce na empresa (número = processo, companhia = "Nome (IATA)", etiqueta = número da etiqueta ou código SID, passageiro, endereço, telefone e e-mail) e o encaminhamento fica com a etapa `AGUARDANDO_MOTORISTA`.
2. **Given** o encaminhamento feito, **Then** os motoristas ativos da empresa recebem o aviso de bagagem nova (HU32), e o passageiro com e-mail recebe o aviso de bagagem encontrada.
3. **Given** um rascunho, **Then** **409**; uma bagagem com encaminhamento ativo, **409**; empresa que não é parceira, **400**; campo obrigatório vazio, telefone ou e-mail fora do formato, **400**; bagagem de outra companhia, **404**.

### User Story 3 - Acompanhar a etapa (Priority: P1)

1. **Given** um motorista da empresa assume o BDO, **Then** a etapa vira `MOTORISTA_DESIGNADO`; ao iniciar a viagem, `A_CAMINHO`; com o comprovante, `ENTREGUE`; com a ocorrência de não entrega, `NAO_ENTREGUE`; ao ser reassumida, volta a `MOTORISTA_DESIGNADO`.
2. **Given** o BDO vinculado como bagagem carona de outra entrega, **Then** a etapa acompanha a entrega principal.
3. **Given** a ficha e a consulta da companhia, **Then** mostram a empresa, o processo, o passageiro, o endereço, a etapa e a autoria do encaminhamento, sem o motorista.

### User Story 4 - Cancelar (Priority: P2)

1. **Given** a etapa `AGUARDANDO_MOTORISTA`, **When** cancelo, **Then** **204**: o BDO sai da empresa e o encaminhamento fica `CANCELADO`; posso encaminhar de novo.
2. **Given** qualquer outra etapa (ou um motorista assumindo ao mesmo tempo), **Then** **409** e nada muda.

## Requirements

- **FR-001**: Parceria companhia × empresa de entrega mantida pela plataforma (RD23).
- **FR-002**: Um encaminhamento ativo por bagagem; só bagagem `REGISTRADA`.
- **FR-003**: O BDO criado pertence à empresa (RLS da empresa); a companhia não lê o BDO nem a entrega.
- **FR-004**: A etapa é mantida pelo banco (trigger em `entrega` e `bagagem_carona`) numa tabela sem RLS, lida só pelo serviço com o tenant do token.
- **FR-005**: Os avisos (motoristas e passageiro) saem depois do commit e nunca impedem o encaminhamento.

## Decisões

- O número do processo é obrigatório (até 30 caracteres): é o número do BDO na empresa e o que o motorista vê.
- O encaminhamento guarda nome e endereço do passageiro para a ficha da companhia; telefone e e-mail ficam só no BDO da empresa.
- Retirar a parceria não cancela o que já foi encaminhado.
- O cancelamento apaga o BDO só se não houver entrega nem bagagem carona ligada a ele (as chaves estrangeiras garantem isso também numa corrida com o motorista).
