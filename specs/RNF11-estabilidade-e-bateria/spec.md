# Feature Specification: RNF11 — App do motorista estável e econômico em bateria

**Feature Branch**: `feature/oportunidades-campo-hu28-hu30`

**Created**: 2026-10-22

**Status**: Implementada (documentação enxuta)

**Origem**: `evidencias/analise-oportunidades.md` §2.8 (pesquisa com entregadores, Q27: "trava ou fecha sozinho" e "gasta muita bateria", 66,7% cada). Requisito: RNF11 em `../../requisitos/02-requisitos-nao-funcionais.md`. Sem HU própria: é um requisito transversal, como os demais RNFs.

## Situação encontrada no código (antes)

- **GPS**: já sob demanda (`shared/geo/posicaoAtual.ts`, sem `watchPosition`) — nada a mudar; a regra 3 do RNF11 formaliza isso.
- **Câmera**: já sob demanda (`<input type="file" capture>`, liberada pelo sistema ao fechar a câmera) — regra 4 formaliza.
- **Consultas periódicas**: a sincronização de reforço (60 s) e a conversa com o passageiro (10 s) continuavam rodando com o app minimizado ou a tela apagada.
- **Falhas**: não havia limite de falha (error boundary) — qualquer erro de renderização deixava a tela branca, o que o motorista percebe como "o app travou/fechou".

## O que foi feito

1. `shared/ui/LimiteDeFalha.tsx` envolve todas as rotas (`App.tsx`, `key` = rota atual): falha de renderização vira tela "Algo deu errado nesta tela" com "Tentar de novo" e "Voltar ao início". A fila offline (IndexedDB) não é afetada.
2. `shared/diagnostico/registroFalhas.ts`: falhas de renderização, `error` e `unhandledrejection` ficam registradas só no aparelho (últimas 20) e aparecem em "Registros do aparelho".
3. `shared/hooks/useIntervaloEmPrimeiroPlano.ts`: intervalo que para com `document.visibilityState = hidden` e executa na hora ao voltar. Usado na sincronização de reforço, na conversa e na faixa de emergências do back-office (HU30).

## Verificação (2026-10-22, navegador contra API real)

- Detalhe da entrega aberto (conversa ativa): **1 requisição em 11 s visível; 0 em 25 s em segundo plano; 1 requisição 2 ms depois de voltar**.
- Resposta malformada do painel simulada (`entregas: null`): em vez de tela branca, a tela de recuperação apareceu; a falha ficou registrada (`Cannot read properties of null (reading 'length')`, tela `/motorista`); "Tentar de novo" recuperou o painel.

## Notas / limites conhecidos

- Consumo real de bateria não foi medido em aparelho: a verificação foi do comportamento (sem consultas em segundo plano, GPS/câmera sob demanda). Uma jornada de teste em celular Android, comparando o consumo em Configurações > Bateria com o app atual, fica como validação de campo.
- As falhas não são enviadas ao servidor (decisão de privacidade e simplicidade); o suporte as vê no próprio aparelho.
