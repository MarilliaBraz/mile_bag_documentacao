# Feature Specification: HU39 — Registrar extravio e receber as correspondências com as bagagens encontradas

**Feature Branch**: `feature/HU39-extravio-e-correspondencias`

**Created**: 2026-11-30

**Status**: Em revisão (aguardando a aprovação da usuária)

**Origem**: sessão de trabalho de 2026-11-30, a partir de conversa de 2026-11-26 com um funcionário de companhia aérea sobre o SITA WorldTracer. Ele apontou que o cruzamento do WorldTracer é "arcaico", "sem filtros precisos" e "sem filtro por categoria de conteúdo": um "livro" registrado num extravio bate com qualquer mala que tenha um livro. HU em `../../HUs/companhia-aerea/HU39-registrar-extravio-e-correspondencias.md`. Fase 1 de 3 (fase 2: semelhança das fotos com pgvector; fase 3: integração com o WorldTracer). Requisitos novos a incluir após a revisão: RF32, RD24, RD25, RI26.

## Como o Milebag supera o cruzamento do WorldTracer

| Problema relatado | Resposta desta HU |
|---|---|
| Conteúdo em texto livre, sem categoria | Conteúdo em lista de itens com categoria de dois níveis (FR-004); o texto livre só complementa |
| Item comum pesa igual a item raro | Peso do item pela raridade na base da companhia (RD25, critério Conteúdo) |
| Filtros pouco precisos | Filtros rígidos mínimos (janela de datas, situação) e todo o resto como pontuação, para não esconder a mala enviada a uma base fora da rota |
| Resultado sem explicação | Cada correspondência traz os motivos, ponto a ponto |
| Cruzamento sob demanda | Cruzamento automático nos dois sentidos, a cada registro ou alteração, com aviso |
| Sugestões repetidas | Correspondência descartada não volta; a confirmação liga a bagagem ao extravio e abre o encaminhamento (HU37) |

## User Scenarios & Testing

### User Story 1 - Registrar o extravio (Priority: P1)

1. **Given** o funcionário em "Registrar extravio", **When** envia aeroporto da reclamação, data do voo, rota (1 a 4 aeroportos, na ordem), tipo, tamanho, cor e nome do passageiro, **Then** a API grava o extravio `ABERTO` com autor, data e o código `EXT-<aeroporto>-<ano>-<NNNNNN>` (sequência nacional, como o SID da RD21).
2. **Given** os opcionais — voo, número do processo, número da etiqueta, telefone, e-mail, sinais, marca, observações, foto, link de localização do item —, **Then** são gravados; o número da etiqueta segue o mesmo formato da HU34.
3. **Given** tipo, tamanho, cor ou sinal fora das opções, aeroporto inexistente, rota vazia ou com mais de 4 aeroportos, data do voo no futuro, e-mail inválido ou link de localização que não seja `https`, **Then** **400**.
4. **Given** um extravio de outra companhia, **Then** **404** em qualquer operação.

### User Story 2 - Conteúdo por categorias (Priority: P1)

1. **Given** um extravio aberto ou uma bagagem encontrada **sem etiqueta registrada**, **When** o funcionário envia a lista de itens (categoria obrigatória; cor, marca e descrição de até 120 caracteres opcionais; até 30 itens), **Then** a lista substitui a anterior.
2. **Given** categoria fora da lista (FR-004), **Then** **400**; bagagem com etiqueta ou rascunho, **409** (a com etiqueta é cruzada pelo número).
3. **Given** a tela de conteúdo, **Then** a categoria é escolhida em dois toques (grupo › item), com busca por nome.

### User Story 3 - Correspondências com motivo (Priority: P1)

1. **Given** um extravio registrado ou alterado, **Then** o Milebag calcula a nota (RD25) contra cada bagagem encontrada `REGISTRADA`, sem encaminhamento ativo nem ligação confirmada, da mesma companhia, registrada entre 2 dias antes da data do voo e 120 dias depois; e grava as de nota ≥ 40.
2. **Given** uma bagagem encontrada registrada ou com o conteúdo alterado, **Then** o mesmo cálculo roda contra os extravios `ABERTOS` cuja data do voo esteja na mesma janela.
3. **Given** número de etiqueta igual nos dois lados, **Then** a correspondência tem nota 100 e o motivo "etiqueta igual", qualquer que seja a descrição.
4. **Given** a ficha do extravio, **Then** aparecem as correspondências em ordem de nota, com foto, código (SID ou etiqueta), aeroporto, data e os motivos; **Given** a ficha da bagagem encontrada, **Then** aparecem os extravios correspondentes, do mesmo jeito.
5. **Given** um recálculo que muda a nota, **Then** a correspondência é atualizada; a que cai abaixo de 40 sai da lista, salvo se já foi confirmada ou descartada.

### User Story 4 - Aviso (Priority: P2)

1. **Given** uma correspondência nova ou que sobe para nota ≥ 75, **Then** quem registrou o extravio e quem registrou a bagagem recebem um aviso no app (o disparo de avisos da HU32), uma vez por correspondência.
2. **Given** o início do funcionário, **Then** há um contador de "correspondências para conferir" (nota ≥ 75, nem confirmadas nem descartadas).

### User Story 5 - Confirmar, descartar e encerrar (Priority: P1)

1. **Given** uma correspondência, **When** o funcionário confirma, **Then** o extravio fica `LOCALIZADO`, guarda a bagagem ligada, quem confirmou e quando; as outras correspondências do extravio e da bagagem deixam de aparecer; **409** se o extravio ou a bagagem já tiver ligação confirmada.
2. **Given** um extravio localizado, **When** o funcionário encaminha a bagagem (HU37), **Then** número do processo, nome, telefone e e-mail do passageiro já vêm preenchidos.
3. **Given** uma correspondência, **When** o funcionário descarta, **Then** ela não volta em nenhum recálculo; o descarte guarda quem e quando.
4. **Given** um extravio localizado por engano, **When** o funcionário desfaz a confirmação antes do encaminhamento, **Then** o extravio volta a `ABERTO` e as correspondências são recalculadas; depois do encaminhamento, **409**.
5. **Given** um extravio aberto, **When** o funcionário encerra com motivo (`INDENIZADO`, `DESISTENCIA`, `DUPLICADO`, `OUTRO`), **Then** fica `ENCERRADO` e sai do cruzamento; nenhum extravio é apagado.

### User Story 6 - Localização do item (Priority: P3)

1. **Given** um extravio com link de localização do item, **Then** a ficha mostra o botão "Ver localização do item", que abre o link fora do Milebag, e a data em que o link foi informado, com o alerta de que esses links expiram.

## Requirements

- **FR-001**: V66 — tabela `extravio` (dados da HU, `situacao` `ABERTO`/`LOCALIZADO`/`ENCERRADO`, `motivo_encerramento`, `bagagem_localizada_id`, `codigo_ext` único, sequência `extravio_seq`) e `extravio_rota` (extravio, ordem, aeroporto), com RLS por tenant como `bagagem_encontrada`. Mesmos `CHECK` de cor, tipo, tamanho e sinais da V43.
- **FR-002**: V67 — tabela `item_conteudo` (dono: `extravio_id` **ou** `bagagem_id`, exatamente um; `categoria`, `cor`, `marca`, `descricao`), com RLS.
- **FR-003**: V68 — tabela `correspondencia` (`extravio_id`, `bagagem_id`, `nota`, `motivos` em JSON, `situacao` `SUGERIDA`/`CONFIRMADA`/`DESCARTADA`, `avisada_em`, autor e data da decisão; único por par), com RLS.
- **FR-004**: enum `CategoriaConteudo` de dois níveis, com a raridade-base de cada item (usada enquanto a companhia tiver menos de 200 bagagens com conteúdo registrado). Grupos: Roupas (camisa, calça, casaco, vestido, roupa íntima, roupa infantil), Calçados, Eletrônicos (notebook, tablet, celular, câmera, fone, carregador/cabo, videogame, drone), Livros e papéis (livro, caderno, documentos), Higiene e beleza (perfume, maquiagem, higiene), Medicamentos e saúde (medicamento, equipamento médico), Acessórios (óculos, relógio, joia, bolsa/carteira), Infantil (brinquedo, item de bebê), Esporte (equipamento esportivo, bicicleta/peça), Instrumentos musicais, Alimentos e bebidas (alimento, bebida alcoólica), Ferramentas, Presentes e outros. Textos pt/es/en.
- **FR-005**: `CalculoCorrespondencia` — função pura (sem banco) que recebe extravio, bagagem e a tabela de raridade e devolve nota e motivos (RD25). Testável isoladamente.
- **FR-006**: `CorrespondenciaService` — recálculo após o commit do registro ou da alteração de qualquer lado (`@TransactionalEventListener(AFTER_COMMIT)`), na mesma companhia (o contexto do tenant é repassado), com limite de 2 000 candidatos por recálculo; confirmação, descarte, desfazer; aviso pelo `DisparadorPush`.
- **FR-007**: `ExtravioService` e `ExtravioController` — registrar, alterar, consultar com filtros (aeroporto, período, situação, texto: código, processo, etiqueta, passageiro), ficha, encerrar.
- **FR-008**: HU37 — o encaminhamento aceita `extravioId` e preenche processo e passageiro a partir dele.
- **FR-009**: contrato em `contracts/extravios-api.md`.
- **FR-010**: app — `companhia/extravios`: registro, conteúdo, ficha com correspondências e motivos, confirmar/descartar/desfazer/encerrar; conteúdo na ficha da bagagem sem etiqueta; contador no início.

## RD25 — Nota da correspondência (proposta)

Soma de pontos, máximo 100. Cada critério só conta quando os dois lados têm o dado; a nota final é reescalada pelo máximo possível com os dados existentes (`pontos / máximo_possível × 100`), para que um registro com pouca informação não seja punido nem favorecido. Tipo, tamanho e cor são obrigatórios dos dois lados, então o máximo possível nunca fica abaixo de 50.

| Critério | Pontos | Regra |
|---|---|---|
| Etiqueta | 100 (decide) | Número igual nos dois lados: nota 100, "etiqueta igual" |
| Tipo | 20 | Igual: 20. Parecidos (mala rígida × mala de tecido; mochila × bolsa): 8 |
| Cor | 20 | Igual: 20. Vizinhas (preta × cinza, branca × bege, bege × marrom, vermelha × laranja, laranja × amarela, azul × roxa, roxa × rosa, vermelha × rosa): 10 |
| Tamanho | 10 | Igual: 10. Vizinho (P × M, M × G): 4 |
| Sinais particulares | 10 | Sinais em comum sobre a união dos sinais dos dois lados |
| Marca | 10 | Igual depois de normalizar (sem acento, maiúsculas, sem espaços) |
| Conteúdo | 25 | `25 × cobertura × evidência`. **Cobertura**: soma da raridade dos itens do extravio que têm par na bagagem (mesma categoria; cor igual ou ausente) sobre a soma da raridade de todos os itens **do extravio**; itens a mais na bagagem não penalizam, porque o passageiro raramente lembra de tudo. **Evidência**: `mín(1, raridade dos pares ÷ 6)`, para que um único item comum não valha o critério inteiro: só "livro" (≈ 1,5) dá cerca de 6 pontos; um "drone" (≈ 5,8), cerca de 24 |
| Rota | 5 | A bagagem foi encontrada num aeroporto da rota do extravio |

**Raridade do item**: `ln((N + 1) / (n_categoria + 1)) + 1`, onde `N` é o total de bagagens com conteúdo registrado na companhia e `n_categoria` quantas têm aquele item. Enquanto `N < 200`, usa-se a raridade-base do FR-004. Exemplo: com 500 bagagens, "roupa" em 450 vale cerca de 1,1; "drone" em 3 vale cerca de 5,8.

**Faixas**: abaixo de 40 não aparece; 40 a 74, "possível"; 75 ou mais, "provável", com aviso. Só a descrição básica igual (tipo, cor e tamanho) dá cerca de 62: "possível", porque malas pretas rígidas são comuns; com um item raro em comum passa de 75; 100 por etiqueta, "certa".

**Motivos**: lista de `{criterio, pontos, texto}`, ex.: `{"CONTEUDO", 18, "3 de 4 itens; drone: item raro"}`. É o que o app mostra.

## Success Criteria

- **SC-001**: no conjunto de teste da homologação (20 pares verdadeiros entre 200 bagagens fictícias), o par verdadeiro fica entre as 3 primeiras correspondências em pelo menos 18 dos 20 casos.
- **SC-002**: o cenário relatado — mala de Porto Alegre enviada por engano a Fortaleza, fora da rota — aparece como "provável" pela descrição e pelo conteúdo.
- **SC-003**: uma bagagem que só tem "livro" em comum com um extravio, e difere em tipo e cor, não aparece (nota abaixo de 40); com o mesmo tipo, a mesma cor e um "drone" em comum, é "provável".
- **SC-004**: recálculo de um registro em menos de 1 s com 5 000 bagagens abertas na companhia (VPS da homologação).

## Assumptions

- **Cruzamento só dentro da companhia nesta fase.** O exemplo relatado (Porto Alegre → Fortaleza) é da mesma companhia. Cruzar descrições entre companhias abriria dados além da busca nacional por etiqueta (RD22), que hoje é a única exceção ao isolamento; fica para uma decisão própria, com análise de LGPD. A busca nacional por etiqueta continua valendo para a bagagem com etiqueta.
- **Sem IA nesta fase.** A nota é determinística e explicável; a semelhança de fotos (pgvector, modelo rodando na VPS) entra na fase 2 como mais um critério.
- **Localização do item**: o Milebag guarda e abre o link gerado pelo passageiro; não lê a localização (não há API pública da Apple para isso). O domínio e a validade do link devem ser conferidos na implementação.
- **Sem integração com o WorldTracer** (RN12): o número do processo é digitado. A API da SITA exige acordo comercial e fica para a fase 3.
- **Pesos e faixas** são o ponto de partida; os pares confirmados e descartados ficam gravados para ajustá-los com dados reais depois do lançamento.
- Os dados do passageiro no extravio seguem a mesma proteção dos dados do passageiro na bagagem com etiqueta (RNF01): só a companhia que registrou os vê.
