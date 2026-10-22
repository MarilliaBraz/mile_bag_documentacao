# HU29 — Reagendar a entrega com o passageiro

**Persona:** Motorista

**Como** motorista,
**eu quero** registrar que combinei com o passageiro uma nova data e faixa de horário para a entrega,
**para que** a próxima tentativa — minha ou de outro motorista — aconteça no horário combinado, e o passageiro receba a confirmação.

**Requisito(s) relacionado(s):** RF22, RF07, RD07, RN05, RI17, RF17, RD15

**Critérios de aceite:**
- Ao registrar uma ocorrência (HU07) com um motivo do tipo reagendamento, devo informar a data e os horários de início e de fim combinados; sem eles, o registro não é aceito.
- O fim deve ser posterior ao início e ainda não ter passado.
- Motivos que não são de reagendamento não pedem janela.
- A entrega é reaberta (RN05) e volta à lista de disponíveis (HU19), mostrando a janela combinada a qualquer motorista; quem a assumir continua vendo a janela no painel e no detalhe.
- O passageiro recebe automaticamente uma mensagem com a nova data e faixa de horário (HU18), quando houver contato.
- O registro funciona offline e é sincronizado depois (HU08).
- O administrador do tenant define quais motivos do catálogo são de reagendamento (HU11).
- As listas continuam na ordem de chegada do BDO: a janela não reordena nada (RN12).
