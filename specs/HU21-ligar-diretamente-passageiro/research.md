# Fase 0 — Pesquisa e Decisões Técnicas: HU21

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

## 1. Link `tel:` nativo, sem serviço de telefonia

**Decision**: A ligação é iniciada por um link HTML padrão `<a href="tel:{telefone}">`, que delega ao sistema operacional do dispositivo a abertura do app de telefone.

**Rationale**: É o mecanismo padrão, sem custo, disponível em qualquer navegador/PWA (RI04) — não exige nenhuma biblioteca ou serviço de telefonia (VoIP, click-to-call de terceiros), consistente com a restrição de pilha 100% software livre/sem custo do piloto (RNF08), já que nem chega a ser uma integração externa.

**Alternatives considered**: Integração com serviço de VoIP/click-to-call — descartada por complexidade e custo desnecessários para o que é, na prática, "abrir o discador com o número já preenchido".

## 2. Sem normalização/validação de formato de telefone nesta HU

**Decision**: O número é usado exatamente como capturado no BDO (RD02), sem normalização de formato (DDI, DDD, espaços) antes de montar o link `tel:`.

**Rationale**: Normalização de telefone é uma preocupação de qualidade de dados na captura/OCR (já registrada como oportunidade separada em `../../evidencias/analise-oportunidades.md` §2.2 — validação de completude do BDO), não desta HU. Introduzir normalização aqui duplicaria essa responsabilidade em dois lugares.

**Alternatives considered**: Validar/normalizar o telefone antes de exibir a opção de ligação — descartado por escopo; se a oportunidade §2.2 for implementada no futuro, o telefone já chegará normalizado a esta HU sem exigir mudança aqui.

## 3. Sem log de chamadas

**Decision**: Nenhum registro é criado quando o motorista aciona a ligação — o app apenas abre o link `tel:` e não tem visibilidade sobre se a chamada de fato ocorreu (isso acontece fora do app, no sistema operacional do dispositivo).

**Rationale**: Não há requisito (RF20/RI15/HU21) pedindo auditoria de chamadas, diferente das mensagens de HU18 (RD14 exige registro). Tecnicamente, o navegador não tem como saber se uma chamada `tel:` foi completada, então um "log de chamada" seria, no máximo, um log de "o motorista tocou no botão" — valor questionável sem ter sido pedido.

**Alternatives considered**: Nenhuma — decorre diretamente da ausência de requisito.
