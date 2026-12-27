# Requisitos Funcionais (RF)

## RF01 — Capturar imagem do BDO (via de contingência)

> **Substituída em 21/11/2026 (CR-08).** A captura do BDO por fotografia foi removida do sistema. O BDO entra pelo e-mail (RF21) ou é incluído pela empresa no painel, colando o telex do WorldTracer ou digitando (API PR #32, app PR #46, migração V49). Os BDOs capturados antes ficam no histórico. Registro da mudança: `Gestão de configuração e mudanças/solicitacoes-de-mudanca.md`, fora deste repositório.

**Descrição:** O sistema deve permitir o registro do BDO por fotografia, com extração automática dos campos do padrão WorldTracer por OCR (Tesseract) e tela de conferência obrigatória, na qual o reconhecimento sugere os valores e o operador confirma. A imagem original deve ser anexada ao registro como prova documental. Esta é a via de contingência do sistema: o motorista deve poder capturar o BDO por fotografia a qualquer momento, mesmo quando o BDO correspondente já deveria ter chegado automaticamente por e-mail (RF21) e, por algum motivo, não apareceu no sistema — sem essa via, uma falha do RF21 pararia a operação do motorista em campo.

**Origem:** Seções 2.2.1 e 3.6 (RF01). Reclassificada como via de contingência em sessão de trabalho de 2026-09-09, quando RF21 (recebimento automático por e-mail) passou a ser a via principal.

## RF02 — Autoatribuir a entrega

**Descrição:** O motorista deve poder atribuir a si mesmo uma entrega a partir de um BDO já disponível no sistema — seja um BDO recém-capturado por fotografia (RF01), seja um BDO recebido automaticamente por e-mail (RF21) e ainda sem motorista responsável.

**Origem:** Seções 2.2.3 e 3.6 (RF02). Descrição desacoplada de "momento da captura fotográfica" em 2026-09-09, para cobrir também a autoatribuição a partir de BDOs recebidos por RF21.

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

**Descrição:** O sistema deve permitir que o motorista envie mensagens de texto livre ao passageiro vinculadas a uma entrega específica (ex.: aviso de chegada, atraso) e receba respostas dele, além de registrar automaticamente, na mesma conversa, notificações de transição de estado da entrega já previstas em RD05 (ex.: viagem iniciada — "saiu para entrega" —, a caminho do endereço, chegada no endereço — RF19 —, comprovante de entrega registrado). A troca ocorre por Telegram e/ou e-mail, conforme o contato do passageiro disponível na entrega — o passageiro responde pelo próprio Telegram ou cliente de e-mail, sem precisar de conta, senha ou instalação de aplicativo próprio do sistema (o Telegram é um aplicativo de terceiros já instalado ou instalável gratuitamente, não um cadastro no Milebag).

**Origem:** Definida em sessão de trabalho de 2026-09-08, a pedido da administração/product owner, com base em `evidencias/pesquisa-entregadores.md` (itens 16, 27, 33, 36) e `evidencias/reclame-aqui-pack-and-go.md` (reclamações sobre horário de entrega não combinado). Depende da revisão de RN12 (remoção da exclusão "atendimento ao passageiro final") e abre uma exceção pontual a RNF08 (API do Telegram não é software livre, mas tem custo zero) — ver RNF08 e `specs/HU18-trocar-mensagens-passageiro/research.md`. Gatilhos "a caminho"/"chegada no endereço" acrescentados em 2026-09-09 (RF19). Canal técnico trocado de WhatsApp Cloud API para API de bots do Telegram em 2026-09-23, para eliminar o risco de custo por conversa e a exigência de verificação comercial (RNF08) — ver `research.md` de HU18.

## RF18 — Visualizar o painel de entregas do dia

**Descrição:** O sistema deve exibir ao motorista um painel com duas listas: (a) os BDOs recebidos e ainda sem motorista responsável, disponíveis para autoatribuição (RF02/RF21); e (b) todas as suas entregas já autoatribuídas (RF02) ainda não encerradas, com um contador visível de quantas restam pendentes. O motorista deve poder abrir o detalhe de qualquer entrega da lista (b) e, ao concluir a baixa (comprovante ou ocorrência), retornar automaticamente a ela. O sistema não define nem otimiza automaticamente a ordem de exibição ou de execução em nenhuma das duas listas.

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir da comparação do ciclo de trabalho do motorista com o fluxograma do app atual (ATIVMOB) — ver `evidencias/analise-fluxograma-ativmob.md` — e da oportunidade já registrada em `evidencias/analise-oportunidades.md` §2.3. **Atenção de escopo:** este requisito é uma visão agregada das entregas já autoatribuídas individualmente pelo motorista (RF02), mais os BDOs ainda não atribuídos por ninguém — não introduz roteirização automática nem otimização de múltiplas paradas, que permanece excluída pela RN12; a lista (a) foi acrescentada em 2026-09-09, quando RF21 passou a gerar BDOs sem motorista responsável, sem um "momento de captura" do próprio motorista para disparar a autoatribuição.

## RF19 — Registrar marcos de progresso da entrega em campo

**Descrição:** O sistema deve permitir que o motorista registre, durante a execução da entrega, os marcos opcionais "a caminho do endereço" e "chegada no endereço" (RD05), sem bloquear o registro direto do comprovante (RF06) ou de ocorrência (RF07) a qualquer momento. Cada marco registrado deve disparar automaticamente uma notificação ao passageiro (RF17/RD14), quando houver contato disponível na entrega (RD02).

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.4), a pedido da administração/product owner.

## RF20 — Ligar diretamente para o passageiro

**Descrição:** O sistema deve exibir, na tela da entrega, uma opção que inicia uma ligação telefônica direta ao passageiro, usando o telefone capturado no BDO (RD02).

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.4), a pedido da administração/product owner.

## RF21 — Receber o BDO automaticamente por e-mail

**Descrição:** O sistema deve monitorar uma caixa de entrada de e-mail própria de cada tenant (endereço dedicado, self-hosted — mesma infraestrutura de e-mail de RF17/HU18, ex.: `bdo-{tenantId}@recebimento.<domínio-da-plataforma>`), extraindo os campos do BDO a partir do conteúdo recebido (o telex do WorldTracer, em formato de texto estruturado) e registrando automaticamente um BDO no sistema, sem exigir fotografia do motorista (RF01) nem a tela de conferência (RN01/RI01, que continuam existindo, mas escopadas apenas à via por OCR). É a via principal de entrada do BDO no sistema; RF01 é a via de contingência para quando esta via falhar, atrasar, ou o e-mail recebido não estiver no formato esperado.

**Origem:** Definida em sessão de trabalho de 2026-09-09, a pedido da administração/product owner, a partir da confirmação de que, na operação real (Pack & Go/ATIVMOB), o BDO já chega automaticamente ao e-mail do tenant e é cadastrado por API — não apenas impresso no balcão, como o TAP original (seção 1.2) assumia. Ver `evidencias/Projeto_de_software_-_ADS_com_TAP.md`, seções 1.2, 1.4 e 2.1, revisadas na mesma sessão. **Atenção de escopo:** o e-mail é recebido na caixa de entrada do próprio tenant (canal que ele já controla hoje, fora do sistema) — o sistema apenas automatiza a leitura desse canal já existente; isso não constitui integração eletrônica direta com os sistemas da companhia aérea, que permanece excluída por RN12.

## RF22 — Reagendar a entrega com o passageiro

**Descrição:** Ao registrar uma ocorrência (RF07) cujo motivo seja do tipo **reagendamento** (RD07), o motorista deve informar a janela de data e horário combinada com o passageiro para a nova tentativa (início e fim). A entrega é reaberta como em qualquer ocorrência (RN05), mas carrega a janela combinada, que passa a ser exibida a qualquer motorista que veja a entrega na lista de disponíveis (RD15) e, depois de autoatribuída, no painel e no detalhe da entrega. O passageiro é avisado automaticamente da janela (RF17), quando houver contato disponível. O sistema não reordena nem prioriza entregas pela janela (RN12).

**Origem:** Definida em sessão de trabalho de 2026-10-22, a pedido da administração/product owner, a partir de `evidencias/analise-oportunidades.md` §2.1: diagnóstico Q31 (reagendamento foi a funcionalidade apontada como de maior impacto, 100% dos votos) e Reclame Aqui #2 e #4 (entregas às 22h/24h apesar de o passageiro ter avisado indisponibilidade).

## RF23 — Acionar alerta de emergência do motorista

**Descrição:** O motorista deve poder acionar, a partir de qualquer tela da aplicação do motorista, um alerta de emergência que registra a sua posição (quando disponível), data e hora e notifica imediatamente os administradores do tenant. O motorista pode cancelar um alerta acionado por engano; o administrador do tenant vê os alertas em aberto no back-office e os marca como atendidos. O alerta não substitui os serviços públicos de emergência: a mesma tela oferece ligação direta para o 190, e é a única opção quando o aparelho está sem conexão.

**Origem:** Definida em sessão de trabalho de 2026-10-22, a pedido da administração/product owner, a partir de `evidencias/analise-oportunidades.md` §2.4 (pesquisa com entregadores, Q30, Q31 e Q33). **Atenção de escopo:** é um recurso motorista → tenant de segurança pessoal, não um canal com o passageiro nem um serviço de atendimento de emergência operado pela plataforma.

## RF24 — Enviar o link "Acompanhe sua bagagem" ao iniciar a viagem

**Descrição:** Ao iniciar a viagem de uma entrega (RF03/RF04), o sistema deve gerar um link de acompanhamento próprio daquela tentativa de entrega (RD17) e enviá-lo: ao passageiro, junto do aviso automático de viagem iniciada (RF17), por e-mail e, quando a conversa no Telegram já estiver vinculada (RD14), também pelo Telegram; e aos administradores do tenant, por e-mail. O link abre, sem login, uma página que mostra a posição atual do motorista, o destino e a etapa da entrega, atualizada periodicamente enquanto a viagem estiver em andamento (RI19). Encerrada a tentativa (comprovante ou ocorrência), a página mostra só o resultado, sem a posição (RN16).

**Origem:** Definida em sessão de trabalho de 2026-10-28, a pedido da administração/product owner. **Atenção de escopo:** o passageiro continua sem conta no sistema — o link é a única forma de acesso dele, e só durante a tentativa em andamento; não é roteirização nem previsão de horário calculada pela plataforma (RN12).

## RF25 — Avisar os motoristas, com som, quando um BDO novo chega por e-mail

**Descrição:** Quando um BDO é registrado automaticamente a partir do e-mail do tenant (RF21), o sistema deve avisar todos os motoristas ativos desse tenant de que há uma bagagem nova disponível para retirar no aeroporto e assumir (RF02). Com o aplicativo aberto, o aviso é um sinal sonoro, uma vibração (quando o aparelho permite) e uma mensagem na tela com o número do BDO, que leva ao painel. Com o aplicativo fechado, o aviso é uma notificação do sistema operacional (push), com o som de notificação do aparelho, para quem permitiu notificações. BDOs capturados por fotografia (RF01) e entregas reabertas (RN05) não disparam o aviso: quem os registrou ou reabriu já sabe deles.

**Origem:** Definida em sessão de trabalho de 2026-10-28, a pedido da administração/product owner. **Atenção de escopo:** a notificação com o aplicativo fechado depende do navegador e do sistema do aparelho (no iPhone, só com o aplicativo instalado na tela inicial); o aviso não é garantia de entrega da notificação nem substitui a consulta ao painel (RD15).

## RF26 — Cadastrar companhias aéreas e seus funcionários

**Descrição:** O administrador da plataforma deve poder cadastrar uma companhia aérea (nome, identificador de acesso e código IATA de duas letras, único no sistema) e convidar por e-mail o primeiro administrador dela, no mesmo fluxo de convite das empresas assinantes (RF10). O administrador da companhia cadastra, altera, ativa e desativa os funcionários da própria companhia e redefine a senha deles, um a um ou em lote, nas mesmas regras do cadastro de motoristas (login único no sistema, senha mínima, senha gerada no lote). Companhias aéreas não têm plano de assinatura nem acesso às funções das empresas de entrega; seus funcionários registram as bagagens encontradas nos aeroportos (RF27, RF28) e consultam o cadastro (RF29).

**Origem:** Definida em sessão de trabalho de 2026-10-28, a pedido da administração/product owner: hoje as companhias aéreas procuram bagagens por fotos em grupos de WhatsApp; o sistema passa a oferecer um cadastro de bagagens encontradas nos aeroportos. **Atenção de escopo:** amplia o TAP (as companhias aéreas passam a ser usuárias do sistema), mas continua sem integração eletrônica com os sistemas delas (RN12).

## RF27 — Registrar bagagem encontrada pela foto da etiqueta

**Descrição:** O funcionário da companhia aérea (RF26) deve poder fotografar a etiqueta de bagagem (o "bag tag" IATA) de uma bagagem encontrada. O sistema lê os dados da etiqueta — primeiro pelo código de barras e, se não conseguir, pelo texto impresso — e apresenta para conferência: número da etiqueta, companhia, aeroporto de destino, voo e nome do passageiro, quando constarem. A localização do registro é a gravada na própria foto (metadados de GPS), quando houver, ou a do aparelho no momento do envio; o sistema indica o aeroporto brasileiro mais próximo, que o funcionário pode trocar. O registro só passa a valer depois da conferência, com número da etiqueta e aeroporto obrigatórios; um registro não conferido pode ser descartado.

**Origem:** Definida em sessão de trabalho de 2026-10-28, a pedido da administração/product owner (RF26): substitui a troca de fotos de etiquetas em grupos de WhatsApp. A leitura usa somente bibliotecas sem custo de licença (RNF08): ZXing para o código de barras e o Tesseract já usado no BDO (RF01) para o texto.

## RF28 — Registrar bagagem encontrada sem etiqueta

**Descrição:** O funcionário da companhia aérea (RF26) deve poder registrar uma bagagem encontrada sem etiqueta a partir de uma fotografia dela. O sistema sugere a cor predominante tirada da foto; o funcionário descreve a bagagem com opções predefinidas — tipo, tamanho, cor e sinais particulares —, com marca e observações opcionais. A localização e o aeroporto seguem o RF27. Ao registrar, o sistema gera o código de bagagem sem identificação (RD21), com QR code, numa etiqueta para imprimir e colar na bagagem. Um registro não conferido pode ser descartado.

**Origem:** Definida em sessão de trabalho de 2026-10-28, a pedido da administração/product owner (RF26): a descrição é por formulário guiado, sem serviço pago de reconhecimento de imagem (RNF08); a cor é extraída da própria foto, sem custo.

## RF29 — Consultar bagagens encontradas, ficha, exportação e busca nacional

**Descrição:** O administrador e os funcionários da companhia aérea (RF26) devem poder consultar as bagagens encontradas pela própria companhia (RF27, RF28), com filtros por aeroporto, período, tipo (com ou sem etiqueta), tipo de volume, cor, situação e texto (número da etiqueta, código SID ou nome do passageiro); abrir cada registro; baixar a ficha em PDF de uma bagagem registrada — foto, dados da etiqueta ou descrição, mapa, coordenadas, aeroporto, autor e data e, na bagagem sem etiqueta, o QR code do código SID —; e exportar o resultado da busca em planilha CSV. Devem poder também procurar um número de etiqueta exato em todas as companhias (busca nacional, RD22).

**Origem:** Definida em sessão de trabalho de 2026-10-28, a pedido da administração/product owner (RF26): é a consulta que substitui a procura por fotos em grupos de WhatsApp.

## RF30 — Encaminhar a bagagem encontrada para entrega

**Descrição:** O administrador e os funcionários da companhia aérea (RF26) devem poder encaminhar uma bagagem encontrada **registrada** (RF27, RF28) para uma empresa de entrega parceira da companhia (RD23), informando o número do processo (referência do WorldTracer), o nome do passageiro, o endereço de entrega e, opcionalmente, o telefone e o e-mail. O sistema cria na empresa escolhida um BDO já confirmado, com origem "companhia aérea", que segue o fluxo normal de entrega (RF21, RF02) e dispara o aviso aos motoristas (RF25); com e-mail informado, avisa o passageiro de que a bagagem foi encontrada e será entregue. A companhia acompanha na ficha e na consulta (RF29) a etapa da entrega e pode cancelar o encaminhamento enquanto nenhum motorista tiver assumido. O administrador da plataforma define as empresas parceiras de cada companhia.

**Origem:** Definida em sessão de trabalho de 2026-10-29, a pedido da administração/product owner: liga a bagagem encontrada pela companhia (RF26 a RF29) à entrega pelas empresas assinantes, sem o envio do BDO por e-mail. Continua sem integração eletrônica com os sistemas das companhias (RN12): o número do processo é digitado.

## RF31 — Página institucional e pedido de demonstração

**Descrição:** O endereço principal do sistema (www.milebag.com.br) deve apresentar o Milebag a quem ainda não é cliente — empresas de entrega de bagagens e companhias aéreas —, explicando o que o sistema faz para cada público com telas reais do produto, e receber pedidos de demonstração por formulário e pelo WhatsApp. O formulário envia o pedido por e-mail à equipe do Milebag (endereço configurável), com o e-mail do interessado como resposta, sem gravar o pedido no banco; exige o consentimento para o contato e se protege contra envio automático (campo-isca, tempo mínimo de preenchimento e limite de pedidos por endereço IP). A página não mostra preços nem prova social que o Milebag não tenha. Quem já está logado é levado à sua área.

**Origem:** Definida em sessão de trabalho de 2026-10-30, a pedido da administração/product owner: o Milebag ainda não tem clientes nem presença pública, e a entrada do sistema levava direto ao login.

## RF32 — Corrigir os dados do passageiro de um BDO já registrado

**Descrição:** O administrador da empresa de entrega deve poder corrigir, pela tela de Entregas, os dados do passageiro de um BDO já registrado (RD02), qualquer que seja a origem dele: o **nome**, o **endereço de entrega** (logradouro, cidade, UF e CEP), o **telefone** e o **e-mail**. Os outros campos do BDO não mudam: o número, as etiquetas e as malas seguem o telex, e o aeroporto de retirada tem a troca de base própria. A correção vale até a entrega ser concluída, inclusive com a viagem em andamento, e não é aceita em entrega concluída ou cancelada, porque a cobrança da viagem feita sai da cidade do BDO. O **motivo é obrigatório**, e cada correção fica registrada, com quem corrigiu, quando, o motivo e o valor anterior e o novo de cada campo, na linha do tempo do histórico da mala. Esse registro nunca é editado nem apagado. O endereço de uma bagagem carona, e o de uma entrega que leva carona, só muda depois de desfeita a carona (RD03). Ao mudar o endereço antes da viagem, a rota já calculada é descartada e o motorista calcula de novo. Com a viagem em andamento, o destino passa para o endereço novo, e é dele que saem o link de acompanhamento do passageiro e o km pago no encerramento. O motorista que está com a entrega é avisado da correção (RF25).

**Origem:** Definida em sessão de trabalho de 2026-11-23, a pedido da administração/product owner: o passageiro costuma ligar mudando o endereço de entrega depois que o BDO já entrou no sistema, e a empresa não tinha como corrigir. Ficou restrita aos dados do passageiro, com o rastro de cada alteração.

## RF34 — Conferir a etiqueta de cada mala na troca de custódia

**Descrição:** Na retirada no aeroporto e na entrega ao passageiro, o motorista deve conferir a etiqueta de cada mala (do BDO e das caronas) lendo o código de barras com a câmera ou digitando o número, também sem internet. O sistema compara com a etiqueta do BDO (RD26) e grava, para cada mala e momento, o resultado: **confere**, **divergente** ou **não conferida**. Divergência e etiqueta sem leitura **não bloqueiam** a etapa: exigem o motivo. Na divergência, a empresa é avisada por e-mail e vê o selo "Etiqueta diferente" na tela Entregas, com os números e o motivo no histórico. A companhia que encaminhou a bagagem (RF30) vê o momento, o resultado e a data e hora, **sem o nome do motorista** e sem os números. O relatório de conformidade previsto na HU40 (parte B) ainda não foi aprovado.

**Origem:** Definida em sessão de trabalho de 2026-12-26, a partir das respostas da ANAC aos pedidos de informação e dos guias públicos da IATA sobre a Resolução 753.
