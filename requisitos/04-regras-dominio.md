# Regras de Domínio (RD)

Conceitos, invariantes e relações estruturais do modelo de domínio do sistema.

## RD01 — Tenant

**Descrição:** Um tenant é uma empresa terceirizada de entrega domiciliar de bagagens. Cada tenant possui, de forma isolada, seus próprios motoristas, bases aeroportuárias, contratos com companhias aéreas e tabelas de tarifa. Todos os tenants são atendidos por uma única instância da aplicação e um único banco de dados, distinguidos por uma coluna discriminadora de propriedade presente nas tabelas do domínio.

**Origem:** Seção 2.4.

## RD02 — BDO (Baggage Delivery Order)

**Descrição:** O BDO é o telex do WorldTracer, emitido pela companhia aérea, que autoriza e formaliza a devolução de uma bagagem irregular ao passageiro. É o documento de origem de toda entrega no sistema — nenhuma entrega existe sem um BDO capturado. Um BDO tem uma **origem** — `EMAIL_AUTOMATICO` (RF21, via principal) ou `FOTO_MANUAL` (RF01, via de contingência) — registrada no momento da criação. Quando a origem é `FOTO_MANUAL`, o BDO permanece associado à imagem original como prova documental (RF01); quando é `EMAIL_AUTOMATICO`, fica associado ao conteúdo do e-mail recebido como prova documental equivalente. Entre os campos extraídos/conferidos (por OCR na via manual, por leitura estruturada do texto do telex na via automática) está o telefone de contato do passageiro e, quando constar no telex, o e-mail — e-mail é usado por RF17 tanto para o canal de e-mail da mensageria quanto como via de convite ao Telegram (o passageiro recebe, por e-mail, um link que abre uma conversa com o bot do Milebag já vinculada a esta entrega — RD14); telefone não é utilizado pela mensageria (a API de bots do Telegram não permite iniciar contato a partir de um número, diferente do WhatsApp originalmente avaliado — ver `specs/HU18-trocar-mensagens-passageiro/research.md`) — quando o e-mail está ausente, a entrega fica sem nenhum canal de mensageria disponível, por não haver via de convite alternativa sem custo (RNF08). Também está entre os campos extraídos o **número de etiqueta de bagagem** (tag number do padrão WorldTracer, formato IATA de 10 dígitos) — identifica fisicamente a mala e é o campo que distingue cada BDO quando há mais de uma bagagem na mesma entrega (RD03).

**Origem:** Seções 1.2 e 2.2.1. Nota sobre telefone/e-mail acrescentada em 2026-09-08, dependência de RF17; revisada em 2026-09-23 (troca do canal técnico de WhatsApp para Telegram, invertendo qual dos dois campos é crítico para a mensageria). Nota sobre número de etiqueta acrescentada em 2026-09-09, a partir da confirmação do item "etiquetas" da tela "Selecionar atividade" do fluxograma ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.1). Campo `origem` (RF01/RF21) e nova redação (o BDO deixa de ser descrito como sempre "impresso") acrescentados em sessão de trabalho de 2026-09-09, a partir da confirmação de que o BDO já chega hoje também por e-mail na operação real — ver `evidencias/Projeto_de_software_-_ADS_com_TAP.md`, seções 1.2/1.4/2.1, revisadas na mesma sessão.

## RD03 — Entrega principal e bagagem carona

**Descrição:** Uma entrega principal pode ter uma ou mais bagagens carona vinculadas a ela. A bagagem carona não constitui uma entrega independente para fins de remuneração — apenas adiciona quilometragem complementar à entrega principal à qual está vinculada.

**Origem:** Seções 2.2 e 3.6 (RF05).

## RD04 — Trajeto da viagem

**Descrição:** O trajeto de uma viagem é reconstruído a partir de uma sequência de registros datados: (a) cada cálculo de rota (RF03) usado pelo motorista durante a execução — incluindo recálculos por desvio —, com quilometragem de ida/volta, praças de pedágio e tempo estimado de cada cálculo; e (b) os checkpoints de GPS capturados nos momentos em que o app já está em uso — partida (RF04), marcos de progresso "a caminho"/"chegada" (RF19) e o comprovante final ou ocorrência (RD06/RD07, que já trazem coordenadas). Ao encerrar a entrega, o sistema consolida essa sequência em quilometragem, pedágio e tempo finais, usados como base do pagamento (RN02). Diferente do modelo anterior, nenhum desses registros é travado como imutável antes do fim da viagem — o motorista pode recalcular a rota quantas vezes forem necessárias, sem perder o histórico dos cálculos anteriores.

**Origem:** Seções 2.2.2 e 3.6 (RF04 original — antigo "snapshot de rota"). Revisado em sessão de trabalho de 2026-09-09, a pedido da administração/product owner: o motorista precisa poder se desviar por problemas reais na estrada, mas a empresa continua precisando conferir a quilometragem realmente percorrida. Substitui o modelo de snapshot único imutável por uma sequência de registros que reconstrói o trajeto real. Ver `evidencias/analise-fluxograma-ativmob.md` §3.2 e RN02/RN14.

## RD05 — Ciclo de vida da entrega

**Descrição:** Uma entrega percorre os seguintes estados: BDO capturado (RF01 ou RF21) → autoatribuído a um motorista (RF02) → rota calculada e viagem iniciada (RD04) → em execução → encerrada com comprovante de entrega (POD) OU com ocorrência registrada e BDO reaberto (retornando ao início do ciclo). Uma entrega não transita para "encerrada com sucesso" sem POD registrado. Quando o BDO é `EMAIL_AUTOMATICO` (RF21), o estado "BDO capturado" já é atingido automaticamente, sem a etapa de conferência que a via `FOTO_MANUAL` (RF01) exige (RN01).

Durante o estado "em execução", o motorista pode registrar dois marcos de progresso opcionais e sequenciais — **"a caminho do endereço"** e **"chegada no endereço"** (RF19) — que são apenas informativos: não bloqueiam nem exigem-se como pré-condição para o registro direto do comprovante (RF06) ou de ocorrência (RF07). Cada marco registrado dispara uma notificação automática ao passageiro (RD14/RF17) e é refletido no painel de entregas do dia (RD15).

**Origem:** Seções 2.2.1 a 2.2.4 e 3.6 (RF01–RF07). Marcos de progresso acrescentados em sessão de trabalho de 2026-09-09, a partir da comparação com a tela real "Preencher" do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.4).

## RD06 — Comprovante de entrega (POD)

**Descrição:** O comprovante de entrega é composto por: foto do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas. É o registro que evidencia, para fins de prestação de contas à companhia aérea, que a entrega foi concluída.

**Origem:** Seção 2.2.4.

## RD07 — Ocorrência

**Descrição:** Uma ocorrência é um evento padronizado (de um catálogo configurável por tenant) registrado quando uma entrega não se concretiza. Toda ocorrência está associada a uma entrega e provoca a reabertura do BDO correspondente.

Cada motivo do catálogo tem um **tipo**: não entrega (padrão) ou **reagendamento** (RF22). Uma ocorrência de motivo do tipo reagendamento carrega obrigatoriamente uma janela combinada com o passageiro (início e fim, fim posterior ao início); ocorrências dos demais motivos não carregam janela. A entrega guarda a janela vigente da ocorrência mais recente — uma nova ocorrência sem reagendamento a descarta; a janela é mantida quando a entrega é autoatribuída de novo, para orientar quem a assumiu. A ocorrência continua imutável (o histórico de janelas fica nas ocorrências).

**Origem:** Seções 2.4 e 3.6 (RF07). Tipo de motivo e janela de reagendamento acrescentados em 2026-10-22 (RF22).

## RD08 — Praça de pedágio

**Descrição:** Uma praça de pedágio é um cadastro por tenant, com valor associado e data de vigência. Os trechos com pedágio identificados numa rota são associados às praças cadastradas para compor o snapshot de rota e o cálculo de reembolso.

**Origem:** Seções 2.5 (Quadro 3) e 3.10 (riscos).

## RD09 — Tabela de tarifa

**Descrição:** Uma tabela de tarifa define valores (fixos e por quilômetro) aplicáveis a uma combinação de tenant, motorista e região. É a base de cálculo do valor devido ao motorista por entrega, no fechamento periódico.

**Origem:** Seções 2.4 e 3.6 (RF08).

## RD10 — Fechamento (período de pagamento)

**Descrição:** Um fechamento agrega, para um período quinzenal, os valores devidos a cada motorista por entregas realizadas e o reembolso de pedágios, tratados como totais separados. O fechamento consome os snapshots de rota e as tabelas de tarifa vigentes no período.

**Origem:** Seções 3.5 e 3.13.

## RD11 — Plano de assinatura

**Descrição:** Um plano de assinatura delimita, por tenant, o número de motoristas ativos permitidos e o volume mensal de BDOs processáveis. Todo tenant está associado a exatamente um plano vigente.

**Origem:** Seção 2.4.

## RD12 — Perfis de usuário

**Descrição:** O domínio reconhece, no mínimo, os perfis de administrador do tenant, operador de back-office e motorista, cada um com autorizações distintas sobre as funcionalidades do sistema, propagadas via claim de tenant e perfil no token de autenticação.

**Origem:** Seções 2.5 e 3.6 (RNF03).

## RD13 — Ajuste de viagem

**Descrição:** Um ajuste é um registro que corrige um dos valores finais calculados de uma viagem já encerrada (quilometragem de ida/volta, tarifa aplicada ou valor de pedágio), feito pelo próprio motorista, sempre com justificativa obrigatória e data/hora do ajuste. Diferente da justificativa de divergência exigida durante a execução da viagem (RN14), o ajuste de RD13 acontece depois, na conferência do relatório quinzenal (RN13/HU17). O ajuste nunca sobrescreve o valor final consolidado do trajeto (RD04) — ele é um registro adicional, vinculado à viagem, que passa a ser o valor usado no fechamento (RN13) enquanto o valor originalmente consolidado permanece preservado no histórico, para auditoria.

**Origem:** Definida em sessão de trabalho de 2026-08-21, a pedido da administração/product owner (RN13, RF16). Redação ajustada em 2026-09-09 (de "viagem congelada"/"snapshot" para "trajeto consolidado"), acompanhando a revisão de RD04/RN02 — o mecanismo de ajuste continua o mesmo.

## RD14 — Mensagem

**Descrição:** Uma mensagem é um registro de comunicação vinculado a uma entrega específica, com autor (motorista, passageiro ou o próprio sistema, no caso de notificação automática de mudança de status), canal (Telegram ou e-mail), conteúdo, data/hora e tipo (manual ou automática). O passageiro não é um perfil de usuário do sistema (RD12) — ele acessa e responde à conversa pelo próprio Telegram ou cliente de e-mail, sem autenticação equivalente à dos demais perfis. O canal Telegram só fica disponível depois que o passageiro abre, uma vez, o link de convite recebido por e-mail (que inicia a conversa com o bot já vinculada a esta entrega) — diferente do e-mail, que está disponível assim que capturado no BDO, sem essa etapa prévia. Uma mensagem nunca existe desvinculada de uma entrega.

**Origem:** Definida em sessão de trabalho de 2026-09-08, a pedido da administração/product owner (RF17). Não consta no TAP original — TAP excluía "atendimento ao passageiro final" do escopo (RN12), exclusão removida nesta mesma sessão. Canais (WhatsApp e e-mail) decididos na mesma sessão — ver exceção a RNF08; canal de mensageria instantânea trocado de WhatsApp para Telegram em 2026-09-23 (mesma exceção a RNF08, motivo revisado).

## RD15 — Painel de entregas do dia

**Descrição:** O painel de entregas do dia é uma visão agregada com duas listas, nenhuma delas constituindo uma entidade própria despachada pelo backoffice: (a) BDOs recebidos (RF01/RF21) ainda sem motorista responsável, disponíveis para autoatribuição (RF02) — incluindo entregas reabertas por ocorrência (RN05), com a janela de reagendamento quando houver (RF22) —; e (b) entregas já autoatribuídas ao motorista (RD05) e ainda não encerradas. Reúne também as bagagens carona vinculadas (RD03) às entregas principais listadas em (b). Exibe um contador de quantas entregas restam pendentes de baixa, referente à lista (b). A ordem de exibição em ambas as listas é a de chegada/captura do BDO — o sistema não calcula nem sugere automaticamente uma sequência ótima de atribuição ou de execução, o que constituiria roteirização automática de múltiplas paradas, excluída pela RN12.

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir da comparação com o fluxograma do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md`) e da oportunidade já registrada em `evidencias/analise-oportunidades.md` §2.3. Lista (a) acrescentada na mesma sessão, quando RF21 (recebimento automático de BDO por e-mail) passou a existir — sem essa lista, um BDO recebido automaticamente não teria como ser descoberto pelo motorista para autoatribuição.

## RD16 — Alerta de emergência

**Descrição:** Um alerta de emergência é um registro do tenant, acionado por um motorista (RF23), composto por: motorista, entrega em andamento no momento (quando houver), coordenadas (opcionais — o alerta nunca deixa de ser registrado por falta de GPS), data e hora do acionamento e situação — `ABERTO`, `CANCELADO` (pelo próprio motorista, acionado por engano) ou `ATENDIDO` (pelo administrador do tenant, com observação opcional, data/hora e autoria). Um alerta nunca é apagado; só muda de situação uma vez, a partir de `ABERTO`. Um motorista tem no máximo um alerta `ABERTO` por vez: acionar de novo devolve o mesmo alerta, em vez de criar outro.

**Origem:** Definida em sessão de trabalho de 2026-10-22 (RF23).

## RD17 — Link de acompanhamento da entrega

**Descrição:** O link de acompanhamento é um registro do tenant ligado a uma tentativa de entrega (o trajeto iniciado, RD04), identificado por um código aleatório não sequencial e impossível de adivinhar, que é a única credencial da página pública. Cada tentativa tem no máximo um link, criado ao iniciar a viagem; uma nova tentativa (entrega reaberta e iniciada de novo, RN05) gera um link novo, e o anterior passa a mostrar o resultado da tentativa a que pertencia. A tentativa guarda a **posição atual** do motorista (coordenadas e data/hora da leitura), substituída a cada envio do aplicativo (RN16).

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF24).

## RD18 — Inscrição de notificação do aparelho

**Descrição:** Uma inscrição de notificação é um registro do tenant que liga uma conta de motorista a um aparelho (navegador) que aceitou receber notificações, composta pelo endereço de entrega fornecido pelo serviço de push do navegador e pelas chaves públicas de criptografia da inscrição. Uma conta pode ter várias inscrições (vários aparelhos); o mesmo aparelho tem no máximo uma inscrição por tenant, passada para a conta que se inscreveu por último. A inscrição é removida quando o motorista desativa as notificações no aparelho, ao sair da conta, ou quando o serviço de push informa que ela não existe mais.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF25).

## RD19 — Companhia aérea

**Descrição:** Uma companhia aérea é um tenant de outro tipo: além das empresas de entrega (`EMPRESA_ENTREGA`, RD01), um tenant pode ser `COMPANHIA_AEREA`, com o código IATA da companhia (duas letras, único entre as companhias). Os dados de uma companhia ficam isolados das demais e das empresas de entrega (RNF01), exceto onde uma regra expressamente abrir a consulta (busca nacional por etiqueta, RF29). Uma companhia aérea tem dois perfis próprios: **administrador da companhia**, que cadastra os funcionários, e **funcionário da companhia**, que registra as bagagens encontradas. Os perfis das empresas de entrega (administrador do tenant, motorista) não existem numa companhia aérea, e vice-versa.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF26).

## RD20 — Bagagem encontrada

**Descrição:** Uma bagagem encontrada é um registro da companhia aérea (RD19), feito por um funcionário a partir de uma fotografia, composto por: tipo (com etiqueta, RF27; sem etiqueta, RF28), fotografia, dados da etiqueta (número, companhia, destino, voo, nome do passageiro — os lidos e os conferidos), localização (coordenadas e se vieram da foto ou do aparelho), aeroporto brasileiro do registro (o mais próximo da localização, ou o escolhido pelo funcionário), distância até ele, autor e data e hora. Situação: `RASCUNHO` (lido, aguardando conferência — pode ser descartado) ou `REGISTRADA` (conferida; não é apagada). O número da etiqueta é o de 10 dígitos do código de barras ou a placa de 2 posições da companhia e 6 dígitos impressa na etiqueta. A bagagem sem etiqueta (RF28) tem, no lugar dos dados da etiqueta, a descrição: tipo (`MALA_RIGIDA`, `MALA_TECIDO`, `MOCHILA`, `BOLSA`, `CAIXA`, `INSTRUMENTO`, `CARRINHO_BEBE`, `OUTRO`), tamanho (`P` até 55 cm, `M` até 70 cm, `G` acima), cor (a sugerida pela foto e a conferida), sinais particulares (`FITA`, `ADESIVO`, `CADEADO`, `AVARIA`), marca e observações; registrada, tem o código SID (RD21).

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF27).

## RD21 — Código de bagagem sem identificação (SID)

**Descrição:** Toda bagagem sem etiqueta registrada recebe um código no formato `SID-<aeroporto>-<ano>-<número>` (ex.: `SID-GRU-2026-000123`): o código IATA do aeroporto do registro, o ano do registro (horário de Brasília) e um número de 6 dígitos de uma sequência nacional, única entre todas as companhias — o código nunca se repete no país e não é reaproveitado. O código não muda depois de gerado, mesmo que o registro seja consultado por outra companhia (RF29). O QR code da etiqueta impressa contém apenas o código.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF28).

## RD22 — Busca nacional por etiqueta

**Descrição:** A busca nacional é a única exceção ao isolamento entre companhias aéreas (RD19, RNF01). Qualquer companhia informa um número de etiqueta exato (RD20) e recebe, de cada bagagem com etiqueta **registrada** com aquele número em qualquer companhia: a companhia que registrou (nome e código IATA), o aeroporto, a data e hora do registro e as coordenadas, quando houver. Não recebe a foto, o nome do passageiro, os demais dados da etiqueta, o autor nem a ficha de outra companhia. Rascunhos e bagagens sem etiqueta não aparecem. Só os campos acima ficam fora do isolamento por companhia no banco.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF29).

## RD23 — Encaminhamento para empresa parceira

**Descrição:** Uma companhia aérea só encaminha bagagens para as empresas de entrega que o administrador da plataforma ligou a ela (parceria); a empresa não recebe bagagem de companhia que não seja parceira. Cada bagagem tem no máximo um encaminhamento ativo. O encaminhamento cria um BDO confirmado na empresa (o BDO pertence à empresa, com o isolamento de sempre) e a companhia passa a ver só a **etapa** da entrega desse BDO — aguardando motorista, motorista designado, a caminho, entregue ou não entregue —, nunca o motorista, a rota nem os demais dados da empresa. Só a etapa fica fora do isolamento por tenant no banco. O encaminhamento pode ser cancelado enquanto a entrega não tiver motorista; o cancelamento remove o BDO da empresa. Retirar uma parceria não afeta os encaminhamentos já feitos. Pela RF34, a companhia vê também o resultado da conferência da etiqueta de cada mala (momento, resultado e data e hora), sem o motorista.

**Origem:** Definida em sessão de trabalho de 2026-10-29 (RF30).

## RD26 — Correspondência entre etiquetas

**Descrição:** Os números são comparados sem espaços, hifens e diferença entre maiúsculas e minúsculas. Dois números de 10 dígitos precisam ser iguais. Entre a forma curta (companhia + 6 dígitos, ex.: `LA123456`) e a de 10 dígitos, os 6 últimos dígitos precisam ser iguais **e** o motorista precisa confirmar que a companhia impressa na etiqueta é a mesma. O código SID (RD21) precisa ser igual. O aplicativo aplica a regra para avisar na hora, e o resultado gravado é sempre o calculado pelo servidor. Motivos: etiqueta de reenvio (rush), número errado no BDO, mala sem etiqueta, etiqueta ilegível e outro (com descrição). BDO sem etiqueta, ou com menos etiquetas do que malas, guarda o número lido como não conferida.

**Origem:** Definida em sessão de trabalho de 2026-12-26, a partir das respostas da ANAC aos pedidos de informação e dos guias públicos da IATA sobre a Resolução 753.
