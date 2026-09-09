# HU19 — Visualizar o painel de entregas do dia

**Persona:** Motorista

**Como** motorista,
**eu quero** ver os BDOs disponíveis para eu atribuir a mim mesmo e todas as minhas entregas do dia ainda pendentes, numa única tela, com um contador de quantas restam,
**para que** eu saiba o que já posso pegar para entregar e quanto trabalho falta, sem precisar fotografar um BDO que a empresa já recebeu digitalmente nem perder o contexto do que já é meu.

**Requisito(s) relacionado(s):** RF18, RD15, RI13, RF21

**Critérios de aceite:**
- Devo ver, numa lista, os BDOs recebidos pelo sistema (por e-mail, RF21, ou por fotografia de outro motorista que não chegou a autoatribuir — caso raro) que ainda não têm motorista responsável, e poder autoatribuir qualquer um deles a mim com um toque (HU02).
- Devo ver, numa segunda lista, todas as entregas autoatribuídas a mim (HU02) que ainda não foram encerradas com comprovante (HU06) ou ocorrência (HU07), incluindo bagagens carona vinculadas (HU05).
- Um contador visível deve mostrar quantas entregas da segunda lista restam pendentes, decrementando a cada baixa registrada.
- A partir de qualquer uma das duas listas, devo poder abrir o detalhe do BDO/entrega (passageiro, endereço, dados do BDO, bagagens vinculadas).
- Ao autoatribuir um BDO da primeira lista, ele deve sumir dela e a entrega correspondente deve aparecer na segunda.
- Ao concluir a baixa de uma entrega, devo retornar automaticamente a esta tela, já atualizada.
- A ordem de exibição em ambas as listas é a de chegada/captura do BDO — o sistema não define nem otimiza automaticamente nenhuma sequência, de atribuição ou de execução (RN12 permanece intacta: isso não é roteirização automática de múltiplas paradas).

**Nota (2026-09-09):** critério da lista de BDOs disponíveis acrescentado quando RF21 (recebimento automático de BDO por e-mail) foi definido — sem essa lista, um BDO recebido automaticamente não teria como ser descoberto pelo motorista para autoatribuição, já que não existe mais um "momento de captura" que a dispare automaticamente. Ver `evidencias/Projeto_de_software_-_ADS_com_TAP.md`, seções 1.2/1.4/2.1.
