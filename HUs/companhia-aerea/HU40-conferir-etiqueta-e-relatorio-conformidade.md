# HU40 — Conferir a etiqueta na troca de custódia e emitir o relatório de conformidade

**Persona:** Motorista; administrador da empresa de entrega; administrador da companhia aérea

**Como** administrador da companhia aérea,
**eu quero** que o motorista confira o número da etiqueta de cada mala na retirada e na entrega, e receber um relatório mensal dos prazos de devolução,
**para que** eu comprove qual mala foi entregue, quando e onde, e se a devolução cumpriu o prazo da Resolução 400 da ANAC.

**Requisito(s) relacionado(s):** RF34, RD26, RI27 (parte A, incluídos em `requisitos/`), RD27 (parte B, a incluir após a aprovação), RF30, RD20, RD23, RNF01

**Critérios de aceite:**
- Na retirada e na entrega, o motorista lê o código de barras de cada mala ou digita o número; o app diz se confere com o BDO.
- Se o número for diferente, o app avisa na hora; para seguir, o motorista informa o motivo, e a empresa de entrega é avisada.
- Mala sem etiqueta, etiqueta ilegível ou falta de internet não impedem a retirada nem a entrega: ficam registradas como "não conferida", com o motivo.
- A conferência aparece no histórico da mala, com data, hora, local e forma de leitura.
- A companhia emite o relatório por mês, aeroporto e tipo de voo, na tela e em CSV, sem dados pessoais do passageiro.
- Quando houver o registro de extravio (HU39), o relatório inclui as malas não localizadas e o prazo da indenização.
