# Contrato de API: Ligação Direta (HU21)

**Feature**: [../spec.md](../spec.md)

Esta HU **não introduz nenhum endpoint novo**. Reaproveita o campo `telefone`, já retornado por `GET /api/v1/entregas/{entregaId}/detalhe` (contrato de HU19, `../HU19-visualizar-painel-entregas-dia/contracts/painel-api.md`).

## Comportamento no front-end (não é uma chamada de API)

- Se `telefone` estiver presente na resposta do detalhe da entrega, o componente `BotaoLigar.tsx` renderiza `<a href="tel:{telefone}">` (FR-001, FR-003).
- Se `telefone` estiver ausente ou vazio, o componente não é renderizado (FR-002).
- Nenhuma requisição de rede é feita ao acionar o link — é tratado inteiramente pelo sistema operacional do dispositivo (ver `research.md`, item 1).
