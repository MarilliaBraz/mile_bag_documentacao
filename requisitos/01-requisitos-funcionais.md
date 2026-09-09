# Requisitos Funcionais (RF)

## RF01 — Capturar imagem do BDO

**Descrição:** O sistema deve permitir o registro do BDO por fotografia, com extração automática dos campos do padrão WorldTracer por OCR (Tesseract) e tela de conferência obrigatória, na qual o reconhecimento sugere os valores e o operador confirma. A imagem original deve ser anexada ao registro como prova documental.

**Origem:** Seções 2.2.1 e 3.6 (RF01).

## RF02 — Autoatribuir a entrega

**Descrição:** O motorista deve poder atribuir a si mesmo a entrega no momento da captura fotográfica do BDO.

**Origem:** Seções 2.2.3 e 3.6 (RF02).

## RF03 — Calcular e recalcular a rota da entrega

**Descrição:** O sistema deve calcular distância, tempo estimado e trechos com pedágio por meio de serviço de rotas de código aberto (Valhalla ou OSRM) sobre dados do OpenStreetMap, permitindo ao motorista escolher entre rotas alternativas sugeridas ou traçar rota própria. O motorista pode repetir esse cálculo quantas vezes forem necessárias durante a execução da viagem — não só antes de partir —, para refletir desvios reais no trajeto (trânsito, obras, bloqueios). A navegação ocorre dentro do próprio aplicativo do motorista; o sistema não delega a navegação a um app de mapas externo.

**Origem:** Seções 2.2.3 e 3.6 (RF03). Recálculo durante a execução e navegação interna (sem handoff a app externo) decididos em sessão de trabalho de 2026-09-09 — ver `evidencias/analise-fluxograma-ativmob.md` §3.2.

## RF04 — Registrar o trajeto real da viagem

**Descrição:** O sistema deve permitir que o motorista recalcule a rota (RF03) quantas vezes forem necessárias durante a execução da viagem, sem bloqueio prévio. Cada cálculo de rota utilizado fica registrado com data e hora e, junto aos marcos de progresso (RF19) e às coordenadas do comprovante final ou ocorrência (RF06/RF07, RD06/RD07), forma uma sequência de checkpoints que reconstrói o trajeto realmente percorrido (RD04). O valor de quilometragem, pedágio e tempo usado como base do pagamento é sempre calculado a partir dessa sequência registrada — nunca de um valor único travado no início da viagem.

**Origem:** Seções 2.2.2 e 3.6 (RF04 original — "congelar a quilometragem da viagem"). Revisado em sessão de trabalho de 2026-09-09, a pedido da administração/product owner: o motorista precisa poder alterar a rota livremente durante a viagem por causa de problemas reais na estrada, mas a empresa continua precisando conferir a quilometragem realmente percorrida, e o app precisa guardá-la para o financeiro do motorista e do tenant. Ver `evidencias/analise-fluxograma-ativmob.md` §3.2 e RN02/RD04/RN14 revisados na mesma sessão.

## RF05 — Vincular bagagem carona

**Descrição:** O sistema deve permitir vincular bagagens adicionais a uma entrega principal, remunerando apenas a quilometragem complementar decorrente da bagagem carona.

**Origem:** Seção 3.6 (RF05).

## RF06 — Registrar o comprovante de entrega (POD)

**Descrição:** O sistema deve registrar o comprovante de entrega com foto do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas, disponibilizando esse conjunto para prestação de contas à companhia aérea. O ciclo da entrega só se encerra mediante esse registro.

**Origem:** Seções 2.2.4 e 3.6 (RF06).

## RF07 — Registrar ocorrências de entrega

**Descrição:** O sistema deve permitir registrar ocorrências padronizadas quando a entrega não se concretizar, reabrindo o BDO correspondente.

**Origem:** Seção 3.6 (RF07).

## RF08 — Configurar tabelas de tarifa

**Descrição:** O sistema deve permitir configurar tarifas por tenant, por motorista e por região, incluindo valores fixos e valores por quilômetro.

**Origem:** Seção 3.6 (RF08).

## RF09 — Gerar o fechamento quinzenal

**Descrição:** O sistema deve emitir relatórios periódicos (quinzenais) de pagamento de entregas e de reembolso de pedágios, separadamente, sem necessidade de ajuste manual.

**Origem:** Seções 3.6 (RF09) e 3.13 (critérios de sucesso).

## RF10 — Gerenciar empresas assinantes

**Descrição:** O sistema deve permitir o cadastro de empresas assinantes (tenants), planos de assinatura e usuários, com convite ao primeiro administrador do tenant no momento do provisionamento.

**Origem:** Seções 2.4 e 3.6 (RF10).

## RF11 — Cadastrar praças de pedágio

**Descrição:** O sistema deve permitir o cadastro das praças de pedágio e de seus valores por tenant, aplicados sempre em ida e volta, com registro da data de vigência de cada valor.

**Origem:** Seções 3.6 (RF11) e 3.10 (riscos, mitigação "registrar data de vigência").

## RF12 — Cadastrar e gerenciar planos de assinatura

**Descrição:** O sistema deve permitir cadastrar planos de assinatura diferenciados por número de motoristas ativos e por volume mensal de BDOs processados, associando cada tenant a um plano.

**Origem:** Seção 2.4.

## RF13 — Parametrizar configurações por tenant

**Descrição:** O sistema deve permitir que cada tenant configure, de forma independente: tabelas de tarifa, motivos de ocorrência, campos obrigatórios no formulário de baixa, bases aeroportuárias, companhias aéreas atendidas, periodicidade do fechamento, identidade visual dos relatórios e o limiar de divergência de trajeto (RN14).

**Origem:** Seção 2.4. Limiar de divergência de trajeto (RN14) acrescentado à lista em sessão de trabalho de 2026-09-09.

## RF14 — Sincronizar dados capturados offline

**Descrição:** O sistema deve sincronizar automaticamente, assim que a conectividade for restabelecida, os dados capturados pela aplicação do motorista durante a operação sem conexão (BDOs, rotas, comprovantes e ocorrências).

**Origem:** Seções 2.5 e 3.5 (escopo incluído — "aplicação do motorista em modo offline, com sincronização automática").

## RF15 — Emitir relatórios com identidade visual por tenant

**Descrição:** O sistema deve gerar os relatórios do fechamento periódico (PDF) com a identidade visual configurada por cada tenant.

**Origem:** Seções 2.4 e 2.5 (Quadro 3, linha "Relatórios").

## RF16 — Emitir relatório de conferência quinzenal do motorista

**Descrição:** O sistema deve permitir que o motorista visualize e imprima seu próprio relatório de entregas do período de fechamento, para conferência, e deve permitir que ele registre uma correção nos dados calculados de uma entrega (quilometragem, tarifa aplicada ou valor de pedágio) diretamente nesse relatório, mediante justificativa obrigatória para cada correção.

**Origem:** Definida em sessão de trabalho de 2026-08-21, a pedido da administração/product owner (RN13).

## RF17 — Trocar mensagens com o passageiro sobre a entrega

**Descrição:** O sistema deve permitir que o motorista envie mensagens de texto livre ao passageiro vinculadas a uma entrega específica (ex.: aviso de chegada, atraso) e receba respostas dele, além de registrar automaticamente, na mesma conversa, notificações de transição de estado da entrega já previstas em RD05 (ex.: viagem iniciada — "saiu para entrega" —, a caminho do endereço, chegada no endereço — RF19 —, comprovante de entrega registrado). A troca ocorre por WhatsApp e/ou e-mail, conforme o contato do passageiro disponível na entrega — o passageiro responde pelo próprio WhatsApp ou cliente de e-mail, sem precisar de conta, senha ou instalação de aplicativo no sistema.

**Origem:** Definida em sessão de trabalho de 2026-09-08, a pedido da administração/product owner, com base em `evidencias/pesquisa-entregadores.md` (itens 16, 27, 33, 36) e `evidencias/reclame-aqui-pack-and-go.md` (reclamações sobre horário de entrega não combinado). Depende da revisão de RN12 (remoção da exclusão "atendimento ao passageiro final") e abre uma exceção pontual a RNF08 (WhatsApp não é software livre) — ver RNF08 e `specs/HU18-trocar-mensagens-passageiro/research.md`. Gatilhos "a caminho"/"chegada no endereço" acrescentados em 2026-09-09 (RF19).

## RF18 — Visualizar o painel de entregas do dia

**Descrição:** O sistema deve exibir ao motorista uma lista com todas as suas entregas autoatribuídas (RF02) ainda não encerradas, com um contador visível de quantas restam pendentes. O motorista deve poder abrir o detalhe de qualquer entrega da lista e, ao concluir a baixa (comprovante ou ocorrência), retornar automaticamente a ela. O sistema não define nem otimiza automaticamente a ordem de execução entre as entregas listadas.

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir da comparação do ciclo de trabalho do motorista com o fluxograma do app atual (ATIVMOB) — ver `evidencias/analise-fluxograma-ativmob.md` — e da oportunidade já registrada em `evidencias/analise-oportunidades.md` §2.3. **Atenção de escopo:** este requisito é uma visão agregada das entregas já autoatribuídas individualmente pelo motorista (RF02) — não introduz roteirização automática nem otimização de múltiplas paradas, que permanece excluída pela RN12.

## RF19 — Registrar marcos de progresso da entrega em campo

**Descrição:** O sistema deve permitir que o motorista registre, durante a execução da entrega, os marcos opcionais "a caminho do endereço" e "chegada no endereço" (RD05), sem bloquear o registro direto do comprovante (RF06) ou de ocorrência (RF07) a qualquer momento. Cada marco registrado deve disparar automaticamente uma notificação ao passageiro (RF17/RD14), quando houver contato disponível na entrega (RD02).

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.4), a pedido da administração/product owner.

## RF20 — Ligar diretamente para o passageiro

**Descrição:** O sistema deve exibir, na tela da entrega, uma opção que inicia uma ligação telefônica direta ao passageiro, usando o telefone capturado no BDO (RD02).

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.4), a pedido da administração/product owner.
