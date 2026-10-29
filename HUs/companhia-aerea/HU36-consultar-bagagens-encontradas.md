# HU36 — Consultar bagagens encontradas, emitir a ficha e buscar a etiqueta no país

**Persona:** Administrador e funcionário da companhia aérea

**Como** administrador ou funcionário da companhia aérea,
**eu quero** consultar as bagagens encontradas pela minha companhia, emitir a ficha de cada uma, exportar a busca e procurar uma etiqueta em todo o país,
**para que** eu ache rápido a bagagem que um passageiro procura, documente o achado e saiba se outra companhia já encontrou aquela bagagem.

**Requisito(s) relacionado(s):** RF29, RD20, RD21, RD22, RI23, RF26, RNF01

**Critérios de aceite:**
- Vejo a lista das bagagens encontradas pela minha companhia, das mais recentes para as mais antigas, e filtro por aeroporto, período, tipo (com ou sem etiqueta), tipo de volume, cor e situação (registrada ou rascunho), e por um texto (número da etiqueta, código SID ou nome do passageiro).
- Abro cada registro e vejo a foto, os dados da etiqueta ou a descrição, o aeroporto, a localização no mapa, quem registrou e quando.
- Baixo a ficha em PDF de uma bagagem registrada, com a foto, os dados ou as características, o mapa, as coordenadas, o aeroporto, quem registrou e quando e, na bagagem sem etiqueta, o QR code do código SID.
- Exporto o resultado da busca em planilha (CSV) com os mesmos filtros.
- Digito um número de etiqueta exato e vejo, em todo o país, por qual companhia, em que aeroporto, quando e em que posição aquela bagagem foi registrada; de outra companhia, não vejo a foto, o passageiro nem a ficha.
- Outra companhia não vê a lista, os registros nem as fichas da minha (RNF01); a busca nacional é a única exceção (RD22).
