# HU37 — Encaminhar a bagagem encontrada para entrega

**Persona:** Administrador e funcionário da companhia aérea

**Como** administrador ou funcionário da companhia aérea,
**eu quero** encaminhar uma bagagem encontrada para uma empresa de entrega parceira, com os dados do passageiro,
**para que** a bagagem chegue ao passageiro sem que eu precise mandar o BDO por fora, e eu acompanhe a entrega até o fim.

**Requisito(s) relacionado(s):** RF30, RD23, RI24, RF29, RF21, RF25, RNF01

**Critérios de aceite:**
- Na ficha de uma bagagem registrada, encaminho a bagagem para entrega: escolho uma das empresas de entrega parceiras da minha companhia e informo o número do processo (a referência do WorldTracer), o nome do passageiro, o endereço de entrega e, se tiver, o telefone e o e-mail. Na bagagem com etiqueta, o nome do passageiro já vem da etiqueta.
- A empresa escolhida recebe o BDO já confirmado, com a companhia, o número do processo, o passageiro e a etiqueta ou o código SID, e os motoristas dela recebem o aviso de bagagem nova (HU32).
- Com e-mail informado, o passageiro recebe um aviso de que a bagagem foi encontrada e será entregue pela empresa escolhida.
- Na ficha e na consulta, vejo em que etapa a entrega está: aguardando motorista, motorista designado, a caminho, entregue ou não entregue (nova tentativa a combinar). Não vejo quem é o motorista.
- Uma bagagem tem um encaminhamento ativo por vez. Posso cancelar o encaminhamento enquanto nenhum motorista tiver assumido a entrega; depois de cancelado, posso encaminhar de novo.
- Só encaminho para empresas parceiras, que o administrador da plataforma liga à minha companhia. Uma empresa de entrega não recebe bagagem de companhia que não seja parceira.
- Outra companhia não vê os encaminhamentos da minha, e a empresa de entrega não vê as bagagens da companhia além do BDO que recebeu (RNF01).
