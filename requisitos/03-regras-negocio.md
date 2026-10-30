# Regras de Negócio (RN)

Políticas da operação de devolução de bagagens que existem independentemente do software e que o sistema deve fazer cumprir.

## RN01 — Conferência obrigatória dos dados extraídos do BDO por fotografia

**Descrição:** O reconhecimento automático por OCR (RF01, via de contingência) apenas sugere os valores dos campos do BDO; o operador deve confirmá-los antes que o registro seja considerado válido. Nenhum BDO capturado por fotografia pode ser processado com base apenas na extração automática, sem conferência humana. **Esta regra não se aplica** ao BDO recebido automaticamente por e-mail (RF21, via principal) — a leitura ali é de texto estruturado, não sujeita ao mesmo risco de erro de reconhecimento de imagem que justifica esta conferência; o motorista ainda vê os dados ao autoatribuir a entrega (RF02), o que funciona como checagem natural.

**Origem:** Seção 2.2.1. Escopo restrito à via por OCR (RF01) em sessão de trabalho de 2026-09-09, quando RF21 passou a existir como via principal sem conferência prévia.

## RN02 — Pagamento calculado sobre o trajeto real reconstruído da viagem

**Descrição:** O valor pago ao motorista deve ser calculado a partir da sequência de cálculos de rota (RF03) e checkpoints de GPS (partida, marcos de progresso RF19, comprovante final ou ocorrência RD06/RD07) registrados durante a execução da viagem (RD04) — não de um único valor travado no início. O motorista pode recalcular a rota livremente durante a execução, sem exigir aprovação prévia, para refletir desvios reais. Cada cálculo e cada checkpoint permanecem no histórico da viagem, de forma que o valor final continue sempre reconstituível a partir desses registros.

**Origem:** Seções 2.2.2 e 3.4. Revisada em sessão de trabalho de 2026-09-09, a pedido da administração/product owner: a trava original ("nunca de uma nova consulta ao serviço de mapas feita posteriormente") impedia o motorista de se adaptar a problemas reais na estrada. A necessidade original de auditabilidade — o valor pago sempre reconstituível a partir de um dado registrado — foi preservada; só o mecanismo mudou, de um snapshot único imutável para uma sequência de registros ao longo da execução (RD04). Ver `evidencias/analise-fluxograma-ativmob.md` §3.2 e RN14 (nova), que trata de grandes divergências.

## RN03 — Cobrança de bagagem carona limitada à quilometragem complementar

**Descrição:** Quando uma bagagem adicional (carona) é vinculada a uma entrega principal, a remuneração do motorista considera apenas a quilometragem complementar decorrente dessa bagagem, e não uma nova viagem completa.

**Origem:** Seções 2.5 (Quadro 3) e 3.6 (RF05).

## RN04 — Entrega só se encerra com comprovante registrado

**Descrição:** O ciclo de uma entrega não pode ser considerado concluído sem o registro do comprovante de entrega (POD), contendo foto do documento assinado, identificação do recebedor, data, hora e geolocalização.

**Origem:** Seção 2.2.4.

## RN05 — Ocorrência de não entrega reabre o BDO

**Descrição:** Quando a entrega não se concretiza, deve ser registrada uma ocorrência padronizada e o BDO correspondente deve ser reaberto para nova tentativa, não podendo permanecer em estado de finalizado sem entrega comprovada.

**Reaberta = disponível de novo (esclarecido em 2026-10-22):** a entrega reaberta fica sem motorista responsável e volta à lista de BDOs disponíveis para autoatribuição (RD15), onde qualquer motorista do tenant — inclusive o mesmo — pode assumi-la. Quando o motivo da ocorrência é do tipo reagendamento (RF22), a entrega reaberta carrega a janela combinada com o passageiro, exibida a quem a assumir.

**Origem:** Seções 3.5 e 3.6 (RF07). Esclarecimento sobre o retorno à lista de disponíveis acrescentado em 2026-10-22: até então a entrega reaberta ficava sem motorista e, ao mesmo tempo, fora da lista de disponíveis (que só considerava BDOs sem nenhuma entrega), ficando invisível para todos — ver `specs/HU29-reagendar-entrega/spec.md`.

## RN06 — Pedágio sempre cobrado em ida e volta

**Descrição:** O valor de reembolso de pedágio é sempre calculado considerando o trajeto de ida e de volta, com base nas praças cadastradas e em vigor na data da viagem.

**Origem:** Seção 3.6 (RF11).

## RN07 — Tarifas parametrizáveis por tenant, motorista e região

**Descrição:** O valor pago por entrega é determinado por tabela de tarifas configurável, podendo variar por tenant, por motorista específico e por região, combinando valores fixos e valores por quilômetro.

**Origem:** Seções 2.4 e 3.6 (RF08).

## RN08 — Fechamento financeiro periódico e segregado

**Descrição:** A apuração de valores devidos aos motoristas é feita em fechamentos quinzenais, com relatórios de pagamento de entregas e de reembolso de pedágios gerados separadamente, sem necessidade de ajuste manual.

**Origem:** Seções 3.5 e 3.13.

## RN09 — Provisionamento de tenant não exige implantação dedicada

**Descrição:** A entrada de uma nova empresa assinante no sistema é feita apenas pela criação do registro do tenant e convite ao primeiro administrador — não pode depender de instalação, configuração de infraestrutura ou intervenção técnica dedicada por cliente.

**Origem:** Seção 2.4.

## RN10 — Planos de assinatura diferenciados por volume de uso

**Descrição:** A comercialização do serviço segue planos de assinatura diferenciados pelo número de motoristas ativos e pelo volume mensal de BDOs processados pelo tenant.

**Origem:** Seção 2.4.

## RN11 — Evolução do sistema aplicada uniformemente a todos os tenants

**Descrição:** Atualizações e correções do sistema devem ser aplicadas de uma só vez a todos os tenants (base compartilhada), não sendo permitido manter versões divergentes por cliente.

**Origem:** Seção 2.4.

## RN12 — Exclusões de escopo da operação

**Descrição:** As seguintes atividades não fazem parte da operação suportada pelo sistema e não devem ser tratadas como responsabilidade dele: integração eletrônica direta com sistemas das companhias aéreas; emissão de documentos fiscais; cobrança automática de assinaturas via gateway de pagamento; roteirização automática com otimização de múltiplas paradas; e tratamento de indenizações por extravio definitivo.

**Origem:** Seções 2.6 e 3.5 (fora do escopo). Revisada em 2026-09-08: a exclusão original também continha "atendimento ao passageiro final", removida a pedido da administração/product owner para viabilizar RF17 (mensageria motorista-passageiro). As demais cinco exclusões permanecem válidas e não foram reavaliadas nesta sessão.

## RN13 — Motorista pode conferir e corrigir seu próprio relatório quinzenal, sempre com justificativa

**Descrição:** Todo motorista pode visualizar e imprimir seu próprio relatório de entregas do período de fechamento (as mesmas entregas que compõem o fechamento gerado pelo tenant em RN08), para conferência antes do pagamento. Nesse relatório, o motorista pode corrigir diretamente os dados calculados de uma entrega específica — quilometragem, tarifa aplicada e valor de pedágio —, mas toda correção exige o preenchimento de uma justificativa obrigatória e fica registrada como um ajuste datado e atribuído ao motorista, sem apagar o valor originalmente consolidado do trajeto (RD04). O fechamento usa o valor mais recente (ajustado, se houver) no cálculo do pagamento.

**Por que isso não contradiz RN02:** o trajeto consolidado da viagem (RD04) continua preservado no histórico e nunca é sobrescrito silenciosamente — o ajuste é um registro adicional, vinculado à viagem, com motivo e autoria explícitos (alinhado ao princípio de auditabilidade de `mile_bag_audite/CONSTITUTION.md` §2). RN02 (revisada em 2026-09-09) permite que o motorista recalcule a rota livremente durante a execução; não permite que o valor final consolidado seja alterado silenciosamente depois de encerrado — só por meio de um ajuste humano, justificado e rastreável (esta RN13).

**Origem:** Definida em sessão de trabalho de 2026-08-21, a pedido da administração/product owner — não consta no TAP original (seção 3.6). Resolve diretamente o problema de divergência entre o valor apurado pela empresa e o esperado pelo motorista, citado como uma das causas do projeto (seção 1.2 do TAP). Redação ajustada em 2026-09-09 (de "snapshot congelado" para "trajeto consolidado"), acompanhando a revisão de RD04/RN02 — o mecanismo do ajuste continua o mesmo.

## RN14 — Divergência significativa de trajeto exige justificativa, sem bloquear a execução

**Descrição:** Uma divergência é considerada significativa quando a quilometragem total do trajeto reconstruído (ida + volta, RD04) supera a quilometragem da rota inicialmente sugerida — o primeiro cálculo de RF03 feito na viagem, antes de qualquer recálculo — em pelo menos **20% OU pelo menos 3 km, o que for maior**. Combinar percentual com um piso absoluto evita dois falsos positivos: em trajetos curtos, uma pequena distância a mais já vira um percentual alto; em trajetos longos, um percentual baixo já representa uma distância grande.

Quando a divergência atinge esse limiar, o motorista deve informar uma justificativa antes de encerrar a entrega (comprovante ou ocorrência) — o sistema não pode bloquear nem impedir que ele conclua a entrega por causa dessa divergência. A justificativa fica registrada junto ao trajeto, para conferência posterior do administrador do tenant.

O limiar padrão (20% ou 3 km, o que for maior) é configurável por tenant (RF13/RI10) — tenants com operações em regiões de trajetos tipicamente mais longos, ou mais sujeitas a obras/trânsito, podem ajustar esse valor para a realidade deles.

**Origem:** Definida em sessão de trabalho de 2026-09-09, como contrapartida à flexibilização de RN02 — preserva o objetivo original de mitigar risco de divergência de quilometragem sem travar a rota do motorista. Limiar (20% ou 3 km, o maior) e configurabilidade por tenant definidos em sessão de trabalho de 2026-09-09.

## RN15 — Dados de contato incompletos no BDO são sinalizados, nunca bloqueiam

**Descrição:** Um BDO cujo endereço de entrega esteja ausente ou sem número (aceita-se "S/N" como número informado), ou cujo telefone do passageiro esteja ausente ou com quantidade de dígitos fora do formato brasileiro (10 a 13 dígitos, com ou sem DDI 55), deve ser **sinalizado** como incompleto — na conferência do OCR (RI01) e nas listas do motorista (RD15) —, para que o motorista saiba antes de sair para a rota que precisará confirmar esses dados. A sinalização **não bloqueia** a confirmação, a autoatribuição nem a entrega: a bagagem continua precisando ser entregue, e o dado pode ser completado por outro canal (ex.: contato com a companhia aérea).

**Origem:** Definida em sessão de trabalho de 2026-10-22, a pedido da administração/product owner, a partir de `evidencias/analise-oportunidades.md` §2.2 (pesquisa com entregadores, Q8: endereço incompleto, 100%; telefone do passageiro errado, 66,7%). A sinalização vale para as duas vias de entrada do BDO (RF01 e RF21) — a via por e-mail não passa pela conferência do OCR, por isso a regra é avaliada sobre o próprio BDO, não só na tela de conferência.

## RN16 — A posição do motorista só é exposta durante a viagem e sem histórico

**Descrição:** A posição do motorista exibida pelo link de acompanhamento (RF24) é só a **última** recebida da tentativa em andamento — o sistema não guarda nem exibe o histórico do percurso para quem tem o link. Quando a tentativa é encerrada (comprovante, ocorrência ou trajeto encerrado), a posição deixa de ser exibida e é descartada; o link passa a mostrar apenas o resultado da entrega. A posição é enviada pelo aplicativo do motorista somente enquanto há viagem em andamento e o aplicativo está em primeiro plano (RNF11); fora disso, a página informa há quanto tempo a posição não é atualizada.

**Origem:** Definida em sessão de trabalho de 2026-10-28, a pedido da administração/product owner (RF24), em atenção à LGPD (RNF03): a localização do motorista é dado pessoal dele, exposta a terceiros (passageiro) apenas na medida necessária à entrega.
