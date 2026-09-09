# HU19 — Visualizar o painel de entregas do dia

**Persona:** Motorista

**Como** motorista,
**eu quero** ver todas as minhas entregas do dia ainda pendentes numa única lista, com um contador de quantas restam,
**para que** eu saiba quanto trabalho falta e possa navegar entre elas sem perder o contexto.

**Requisito(s) relacionado(s):** RF18, RD15, RI13

**Critérios de aceite:**
- A lista deve exibir todas as entregas autoatribuídas a mim (HU02) que ainda não foram encerradas com comprovante (HU06) ou ocorrência (HU07), incluindo bagagens carona vinculadas (HU05).
- Um contador visível deve mostrar quantas entregas restam pendentes, decrementando a cada baixa registrada.
- A partir da lista, devo poder abrir o detalhe de qualquer entrega (passageiro, endereço, dados do BDO, bagagens vinculadas).
- Ao concluir a baixa de uma entrega, devo retornar automaticamente a essa lista, já atualizada.
- A ordem das entregas na lista é a que eu mesmo determinar (ex.: ordem de captura) — o sistema não define nem otimiza automaticamente a sequência de execução entre elas (RN12 permanece intacta: isso não é roteirização automática de múltiplas paradas).
