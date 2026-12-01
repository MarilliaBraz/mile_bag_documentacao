# HU35 — Registrar bagagem encontrada sem etiqueta

**Persona:** Funcionário da companhia aérea

**Como** funcionário da companhia aérea,
**eu quero** fotografar uma bagagem encontrada sem etiqueta, descrevê-la com poucos toques e colar nela um código do Milebag,
**para que** ela possa ser reconhecida pelo passageiro e localizada no cadastro, mesmo sem nenhum dado do dono, em vez de virar uma foto enviada a um grupo de WhatsApp.

**Requisito(s) relacionado(s):** RF28, RD20, RD21, RI22, RF26, RNF08

**Critérios de aceite:**
- Pelo celular, fotografo a bagagem; o sistema sugere a cor predominante tirada da foto, que posso trocar.
- Descrevo a bagagem com opções de toque: tipo (mala rígida, mala de tecido, mochila, bolsa, caixa, instrumento musical, carrinho de bebê ou outro), tamanho (P, M ou G), cor e sinais particulares (fitas, adesivos, cadeado, avarias); marca e observações são opcionais.
- A localização e o aeroporto funcionam como no registro com etiqueta (HU34): da foto ou do celular, com o aeroporto mais próximo sugerido.
- Só registro com tipo, tamanho, cor e aeroporto preenchidos.
- Ao registrar, o sistema gera o código de bagagem sem identificação (ex.: `SID-GRU-2026-000123`), único no país, com QR code, numa etiqueta pronta para imprimir e colar na bagagem.
- Posso descartar a foto antes de registrar; depois de registrada, a bagagem não é apagada.
- No meu início, os registros recentes mostram o código SID, o tipo e a cor das bagagens sem etiqueta; posso reabrir a etiqueta para imprimir de novo.
- Outra companhia não vê os registros da minha (RNF01).
