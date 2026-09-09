# Fase 1 — Modelo de Dados: HU21

**Feature**: [spec.md](./spec.md)

Esta HU não introduz nenhuma entidade, campo ou migração nova. Consome exclusivamente o telefone já capturado no BDO (RD02, `../HU01-capturar-bdo-por-fotografia/data-model.md`, campo `camposExtraidos`), já exposto pelo endpoint de detalhe da entrega (`GET /api/v1/entregas/{entregaId}/detalhe`, contrato de HU19).

**Regra de exibição** (FR-001, FR-002): a opção de ligação é exibida se, e somente se, o telefone estiver presente (não nulo/vazio) nos campos extraídos do BDO associado à entrega — mesma condição de presença já usada por RD02 para decidir o canal de mensageria de HU18.

**Nenhum relacionamento novo.**
