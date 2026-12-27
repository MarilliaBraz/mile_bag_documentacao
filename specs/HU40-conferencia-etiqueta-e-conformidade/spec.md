# Feature Specification: HU40 — Conferência da etiqueta e relatório de conformidade

**Feature Branch**: `feature/HU40-conferencia-etiqueta-e-conformidade`

**Created**: 2026-12-26

**Status**: Parte A aprovada pela usuária em 2026-12-26; Partes B e C em revisão

**Origem**: sessão de trabalho de 2026-12-26, a partir das respostas da ANAC aos pedidos 50001.230486/2026-14 e 12169165 e da leitura dos guias públicos da IATA. HU em `../../HUs/companhia-aerea/HU40-conferir-etiqueta-e-relatorio-conformidade.md`.

## Base normativa

| Fonte | O que diz | Efeito nesta HU |
|---|---|---|
| Resolução ANAC 400/2016, art. 32, §2º | Devolver a bagagem extraviada em até 7 dias (doméstico) ou 21 dias (internacional) | Prazo do relatório |
| Resolução ANAC 400/2016, art. 32, §3º | Não localizada no prazo, indenizar em até 7 dias | Prazo da indenização (Parte C) |
| Resposta da ANAC, 23/12/2026 | A Agência não recebe das companhias os dados de RIB, prazo e indenização, e o envio não é obrigatório | O relatório é de uso da companhia, **não** é uma obrigação perante a ANAC |
| Guia da Resolução IATA 753, ed. 4.0 (nov/2023), seções 6.1 a 6.6 | Pontos obrigatórios: aceitação, carregamento, transferência e chegada. O número de 10 dígitos é obrigatório em todo registro; o registro manual é válido. Para a entrega direta, inclusive de mala atrasada fora do aeroporto, sugere número, voo de chegada, estação, hora, local e ação | Dados gravados na conferência |
| Resolução IATA 740, pelo informe público da IATA sobre o LPN | 1 dígito inicial + 3 do emissor + 6 de série; o número pode se repetir em 72 horas ou menos | Regra de comparação (RD26) |
| LGPD | A companhia é controladora; a empresa de entrega, operadora; o Milebag, suboperador | Relatório sem dados pessoais |

**Limites da fonte**: os textos oficiais das Resoluções 740 e 753, da RP 1740c e da ISO/IEC 18000-63 não foram lidos (não são públicos). Usar "registro alinhado ao guia da Resolução 753"; nunca "certificado" nem "em conformidade com a IATA".

## O que já existe e será reaproveitado

- `ConferenciaMalas` (app): lembra a quantidade de malas e pede "Conferi as malas" na retirada e na entrega. Não lê nem grava a etiqueta. **Será ampliado, não duplicado.**
- `retirada_bagagem` e `comprovante_entrega`: foto, data, hora e local. Não têm o número conferido.
- `encaminhamento_entrega`: abertura do processo, tipo de voo, coleta e entrega. O painel (30 dias) já calcula o prazo de cada processo.
- Exportação em CSV na consulta de bagagens; fila offline do motorista.

## User Scenarios & Testing

### Parte A — User Story 1: Conferir na retirada (Priority: P1)

1. **Given** um BDO com etiqueta, **When** o motorista lê o código de barras ou digita o número e ele corresponde (RD26), **Then** a mala fica `CONFERE`.
2. **Given** um número diferente, **Then** o app mostra o esperado e o lido, em vermelho e com texto; o motorista lê de novo ou segue com um motivo, e a mala fica `DIVERGENTE`.
3. **Given** etiqueta ausente ou ilegível, ou BDO sem etiqueta, **Then** o motorista escolhe o motivo e segue; a mala fica `NAO_CONFERIDA`.
4. **Given** um BDO com várias etiquetas ou com bagagem carona, **Then** cada mala tem a sua conferência.
5. **Given** o celular sem internet, **Then** a conferência entra na fila com a retirada e mantém a hora da captura; o reenvio não duplica.

### Parte A — User Story 2: Conferir na entrega (Priority: P1)

1. **Given** a etapa de entrega, **Then** valem as mesmas regras, antes do comprovante.
2. **Given** uma mala `DIVERGENTE` na retirada ou na entrega, **Then** o administrador da empresa de entrega recebe um aviso.
3. **Given** o histórico da mala, **Then** mostra as duas conferências, com data, hora, local, forma de leitura, resultado e motivo.

### Parte B — User Story 3: Relatório de conformidade (Priority: P1)

1. **Given** o administrador da companhia, **When** escolhe o período de abertura (até 12 meses), o aeroporto e o tipo de voo, **Then** vê por mês: processos abertos, entregues no prazo, entregues fora do prazo, em aberto no prazo, em aberto com prazo vencido, percentual no prazo e tempo médio até a entrega.
2. **Given** processos cancelados, **Then** ficam em coluna própria e fora do percentual.
3. **Given** o mesmo filtro, **When** exporta, **Then** o CSV tem os mesmos números da tela, sem nome, contato nem endereço.
4. **Given** outra companhia, **Then** os processos dela nunca entram no relatório (RNF01).
5. **Given** o relatório, **Then** mostra também quantas entregas tiveram a etiqueta conferida, divergente e não conferida.

### Parte C — User Story 4: Prazo da indenização (Priority: P2, depende da HU39)

1. **Given** um extravio não localizado até o fim do prazo de devolução, **Then** o painel mostra a data limite da indenização (prazo de devolução + 7 dias).
2. **Given** a indenização lançada, **Then** o relatório informa se foi paga no prazo.

**Por que depende da HU39**: hoje o processo só entra no Milebag quando a mala já foi encontrada e encaminhada. A mala nunca localizada não tem registro, então não há de onde contar esse prazo. Sem a HU39, o relatório informa que não cobre as malas não localizadas.

## Requirements

- **FR-001**: tabela `conferencia_etiqueta` (V69), uma linha por mala e momento: entrega, BDO, motorista, momento (`RETIRADA`/`ENTREGA`), retirada ou comprovante a que pertence, número esperado, número lido, origem (`CODIGO_BARRAS`/`DIGITADO`/`SEM_LEITURA`), resultado, motivo, complemento, data e hora da captura. A posição, a repetição do envio e o registro sem internet já estão na retirada e no comprovante, e não são copiados. RLS por tenant.
- **FR-002**: comparação em função pura, sem banco, na API; o app usa a mesma regra para avisar sem internet, e o resultado que vale é o da API.
- **FR-003**: o app ainda não atualizado (sem o campo) continua aceito e não gera nenhuma linha: a tela da companhia diz "Sem conferência registrada". Evento da fila offline nunca é recusado por falta de motivo: fica `NAO_INFORMADO`.
- **FR-004**: leitura do código de barras (Interleaved 2 of 5, 10 dígitos) pela câmera, no Android e no iPhone; digitação sempre disponível. Biblioteca: `@zxing/library` (Apache 2.0), em JavaScript puro, porque o leitor nativo do navegador não existe em todos os aparelhos e a política de segurança do site não permite WebAssembly.
- **FR-005**: relatório calculado no banco, por companhia e no fuso de Brasília; CSV protegido contra fórmulas de planilha.
- **FR-006**: a origem da leitura aceita um valor novo no futuro (RFID, RP 1740c) sem mudar a tabela. **RFID está fora do escopo**: exige leitor UHF, que o celular comum não tem.
- **FR-007**: textos em pt, es e en; divergência nas cores de erro, sempre com texto.

## RD26 — Correspondência entre etiquetas

1. Tirar espaços e hifens; passar para maiúsculas.
2. Dois números de 10 dígitos: precisam ser **iguais**.
3. `LA123456` contra 10 dígitos: os 6 dígitos de série precisam ser iguais, **e** o emissor precisa ser da mesma companhia. O catálogo de companhias não tem hoje o código numérico do emissor; enquanto não tiver, o app pede que o motorista confirme a companhia impressa e grava o motivo "série igual".
4. Código SID (mala sem etiqueta): comparar com o QR code do SID.
5. O número sozinho não identifica a mala para sempre, porque pode se repetir: a conferência é sempre contra o BDO da entrega.

## RD27 — Contagem do prazo no relatório (proposta)

Prazo = abertura do processo + 7 ou 21 dias, a mesma conta do painel. "No prazo" compara a hora da entrega com esse limite. O mês é o da **abertura** do processo.

## Success Criteria

- **SC-001**: nos testes, nenhuma mala com número diferente é registrada como `CONFERE`.
- **SC-002**: a conferência de uma mala com etiqueta legível leva menos de 15 segundos no celular.
- **SC-003**: os totais do relatório batem com a soma dos processos do período, na tela e no CSV.
- **SC-004**: retirada e entrega continuam possíveis sem internet e sem etiqueta.

## Impacto e riscos

- **Motorista**: um passo a mais em duas telas. Atenuação: leitura rápida e nenhum bloqueio por falta de etiqueta.
- **Dados antigos**: as entregas anteriores aparecem como "sem conferência", nunca como erro.
- **RD23**: hoje a companhia só vê a etapa da entrega. Mostrar o resultado da conferência amplia essa regra (aprovado, decisão 2).
- **Numeração**: a HU39 reservou o RF32 e as migrações V66 a V68, que já foram usados por outras funções. Esta HU usa RF34, RD26, RD27 e RI27 e deixa o RF33 para a HU39. O número da migração sai no `plan.md`.

## Decisões da usuária (2026-12-26)

1. **Etiqueta diferente não bloqueia**: o app exige o motivo e avisa a empresa de entrega.
2. **A companhia vê o resultado da conferência** (resultado, data e hora), sem o nome do motorista. Amplia a RD23.
3. **Ordem**: Parte A, depois Parte B; a Parte C junto com a HU39.
