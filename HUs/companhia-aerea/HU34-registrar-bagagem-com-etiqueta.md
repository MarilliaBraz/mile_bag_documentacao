# HU34 — Registrar bagagem encontrada pela foto da etiqueta

**Persona:** Funcionário da companhia aérea

**Como** funcionário da companhia aérea,
**eu quero** fotografar a etiqueta de uma bagagem encontrada e ter os dados e o local registrados automaticamente,
**para que** a bagagem fique localizável no cadastro da companhia, sem depender de fotos trocadas em grupos de WhatsApp.

**Requisito(s) relacionado(s):** RF27, RD20, RI21, RF26, RNF08

**Critérios de aceite:**
- Pelo celular, fotografo a etiqueta; o sistema lê o código de barras e, se não der, o texto impresso.
- Vejo para conferir: número da etiqueta, companhia, aeroporto de destino, voo e nome do passageiro — os que foram lidos já preenchidos, os outros em branco.
- A localização vem da própria foto, se ela tiver GPS, ou do celular; a tela diz de onde veio.
- O sistema sugere o aeroporto brasileiro mais próximo, com a distância; posso escolher outro, e sem localização escolho na lista.
- Só registro com número da etiqueta e aeroporto preenchidos.
- Posso descartar uma leitura que não quero registrar; depois de registrada, a bagagem não é apagada.
- No meu início vejo os registros recentes da minha companhia e os meus rascunhos por conferir.
- Outra companhia não vê os registros da minha (RNF01).
