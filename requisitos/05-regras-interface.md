# Regras de Interface (RI)

Regras sobre como o usuário interage com o sistema ou sobre o comportamento exigido da interface, em cada aplicação (back-office e aplicação do motorista).

## RI01 — Tela de conferência obrigatória após OCR

**Descrição:** Após a extração automática dos campos do BDO por OCR (RF01, via de contingência por fotografia), o sistema deve apresentar uma tela de conferência exibindo os valores sugeridos, exigindo confirmação (ou correção) do operador antes de permitir o avanço do fluxo. Não deve existir caminho que salve o registro diretamente a partir do OCR sem essa etapa. Esta regra não se aplica ao BDO recebido automaticamente por e-mail (RF21, via principal) — ver RN01.

**Origem:** Seção 2.2.1. Escopo restrito à via por OCR (RF01) em sessão de trabalho de 2026-09-09.

## RI02 — Interface do motorista otimizada para uso em campo

**Descrição:** A interface da aplicação do motorista deve ser projetada para uso em smartphone, durante a rota, priorizando o mínimo de toques possível para concluir cada etapa da entrega (autoatribuição, escolha de rota, comprovante, ocorrência).

**Origem:** Seção 3.6 (RNF04).

## RI03 — Escolha de rota entre alternativas ou traçado próprio, a qualquer momento da execução

**Descrição:** Ao calcular ou recalcular a rota de uma entrega — a qualquer momento durante a execução da viagem, não só antes de partir —, a interface deve apresentar ao motorista as rotas alternativas sugeridas pelo serviço de mapas e permitir, como opção explícita, o traçado de uma rota própria diferente das sugeridas. Cada recálculo deve deixar claro ao motorista que o cálculo anterior continua preservado no histórico do trajeto (RD04), não é descartado.

**Origem:** Seção 2.2.3. Recálculo a qualquer momento da execução acrescentado em sessão de trabalho de 2026-09-09, acompanhando a revisão de RD04/RN02.

## RI04 — Aplicação do motorista como PWA instalável

**Descrição:** A aplicação do motorista deve ser entregue como aplicação web progressiva (PWA), instalável no dispositivo, com acesso à câmera (captura de BDO e de comprovante) e ao GPS (geolocalização), e com armazenamento local para operação offline.

**Origem:** Seção 2.5 (Quadro 3).

## RI05 — Indicação visível de operação offline e status de sincronização por item

**Descrição:** Quando a aplicação do motorista estiver operando sem conexão, a interface deve indicar esse estado ao usuário. Além de um indicador agregado de quantos itens estão pendentes, cada comprovante, ocorrência ou marco de progresso (RF19) capturado deve exibir seu próprio status individual — "pendente de sincronização", "sincronizado com sucesso" ou "falha ao sincronizar" — para que o motorista tenha certeza, item a item, de que o registro chegou ao back-office.

**Origem:** Seções 2.5 e 3.6 (RNF02). Granularidade por item acrescentada em sessão de trabalho de 2026-09-09, motivada pelo passo "fora do sistema" do fluxograma ATIVMOB — reenvio manual de fotos por WhatsApp ao grupo "Monitoramentos" por falta de confiança na sincronização (`evidencias/analise-fluxograma-ativmob.md` §3.3).

## RI06 — Back-office responsivo para administrador do tenant e provedor

**Descrição:** A aplicação de back-office (React/TypeScript) deve ser responsiva, atendendo tanto ao administrador do tenant quanto ao provedor da plataforma, com tipagem estática aplicada às regras de exibição de valores monetários e de tarifas.

**Origem:** Seção 2.5 (Quadro 3).

## RI07 — Relatórios com identidade visual por tenant

**Descrição:** As telas de configuração do back-office devem permitir que cada tenant defina sua identidade visual (ex.: logotipo, cabeçalho) e essa identidade deve refletir-se nos relatórios periódicos emitidos em PDF.

**Origem:** Seções 2.4 e 2.5 (Quadro 3).

## RI08 — Atribuição visível do OpenStreetMap nas telas de mapa

**Descrição:** Toda tela que exibir um mapa construído sobre dados do OpenStreetMap deve apresentar, de forma visível, a atribuição exigida pela licença ODbL.

**Origem:** Seção 3.11 (recursos e tecnologias, "licenciamento").

## RI09 — Onboarding de tenant por convite ao primeiro administrador

**Descrição:** O fluxo de cadastro de uma nova empresa assinante deve, ao final do provisionamento do tenant, disparar um convite (por e-mail ou mecanismo equivalente) ao primeiro administrador, sem exigir etapas manuais adicionais de configuração para que o tenant comece a operar.

**Origem:** Seção 2.4.

## RI10 — Formulário de baixa com campos obrigatórios configuráveis por tenant

**Descrição:** A interface de registro de ocorrência ou de encerramento de entrega ("baixa") deve exibir campos obrigatórios que variam conforme a configuração definida por cada tenant, e não um formulário fixo único para todos os clientes.

**Origem:** Seção 2.4.

## RI11 — Relatório quinzenal do motorista imprimível, com ajuste sempre justificado

**Descrição:** A tela de relatório quinzenal do motorista deve ser otimizada para impressão (layout limpo, sem elementos de navegação, pronta para gerar PDF/imprimir). Cada linha editável (quilometragem, tarifa aplicada, valor de pedágio) deve exigir o preenchimento do campo de justificativa antes de permitir salvar a correção — não deve existir caminho para registrar um ajuste sem justificativa. O valor originalmente consolidado do trajeto (RD04) deve continuar visível (ex.: riscado ou em um histórico), ao lado do valor ajustado.

**Origem:** Definida em sessão de trabalho de 2026-08-21, a pedido da administração/product owner (RN13, RF16). Redação ajustada em 2026-09-09 ("valor original congelado" → "valor originalmente consolidado do trajeto"), acompanhando a revisão de RD04/RN02.

## RI12 — Conversa por entrega, acessível ao motorista no app e ao passageiro por canal externo

**Descrição:** A aplicação do motorista deve exibir, para cada entrega, uma conversa única com o passageiro (mensagens manuais e notificações automáticas em uma mesma linha do tempo), seguindo o mesmo princípio de mínimo de toques (RI02). O passageiro acessa essa mesma conversa por um canal externo ao sistema autenticado, restrito apenas à entrega em questão — sem exigir cadastro, senha ou instalação de aplicativo.

**Origem:** Definida em sessão de trabalho de 2026-09-08, a pedido da administração/product owner (RF17, RD14).

## RI13 — Painel de atividades com contador de pendentes e retorno pós-baixa

**Descrição:** A tela inicial da aplicação do motorista deve exibir duas listas (RD15): os BDOs disponíveis para autoatribuição e as entregas autoatribuídas ainda pendentes, esta última com um contador visível de quantas restam. Tocar num BDO disponível autoatribui a entrega (RF02) com um toque. Ao concluir a baixa de uma entrega — comprovante (HU06) ou ocorrência (HU07) —, a interface deve retornar automaticamente a essa tela, com o contador já atualizado, seguindo o princípio de mínimo de toques (RI02).

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir da comparação com o fluxograma do ATIVMOB — ver `evidencias/analise-fluxograma-ativmob.md`. Lista de BDOs disponíveis acrescentada na mesma sessão, dependência de RF21.

## RI14 — Marcos de progresso como ações de um toque

**Descrição:** A tela da entrega deve oferecer os marcos "a caminho do endereço" e "chegada no endereço" (RF19) como ações de um toque cada, seguindo o princípio de mínimo de toques (RI02). O painel de entregas do dia (RD15/HU19) deve refletir o marco mais recente de cada entrega, além do contador geral de pendentes.

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.4).

## RI15 — Botão de ligação direta ao passageiro

**Descrição:** A tela da entrega deve exibir um botão de ligação direta (ex.: link `tel:`) para o telefone do passageiro (RD02, RF20), disponível no mesmo local onde a conversa por entrega é exibida (RI12).

**Origem:** Definida em sessão de trabalho de 2026-09-09, a partir do print real da tela "Preencher" do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §3.4).

## RI16 — Aviso de dados de contato incompletos do BDO

**Descrição:** Quando um BDO está incompleto segundo a RN15, a interface do motorista deve exibir um aviso (ícone + texto, nunca só cor) dizendo o que falta — "Endereço sem número", "Telefone ausente" etc. — em três lugares: na tela de conferência do OCR (atualizado enquanto o motorista corrige os campos), no cartão do BDO na lista de disponíveis (RD15) e no detalhe da entrega. O aviso não impede nenhuma ação.

**Origem:** Definida em sessão de trabalho de 2026-10-22 (RN15).

## RI17 — Janela de reagendamento no registro de ocorrência e nas listas

**Descrição:** No formulário de ocorrência (RF07), ao escolher um motivo do tipo reagendamento (RD07), devem aparecer os campos de data, horário de início e horário de fim combinados com o passageiro, obrigatórios para esse motivo e ausentes para os demais; o fim deve ser posterior ao início e ainda não ter passado. A janela combinada é exibida em destaque no cartão da entrega na lista de disponíveis, no painel e no detalhe da entrega (RD15), sem alterar a ordem das listas.

**Origem:** Definida em sessão de trabalho de 2026-10-22 (RF22).

## RI18 — Botão de emergência sempre ao alcance

**Descrição:** Toda tela da aplicação do motorista deve oferecer o acesso ao alerta de emergência (RF23) no cabeçalho, com no máximo dois toques até o envio (abrir → confirmar) e, na mesma tela, a ligação direta para o 190. Sem conexão, a tela informa que o alerta não pode ser enviado e destaca a ligação para o 190. Depois de enviado, a tela confirma a data e hora do envio e oferece "Cancelar alerta (acionei por engano)". No back-office do administrador do tenant, alertas em aberto aparecem em destaque em todas as telas até serem marcados como atendidos.

**Origem:** Definida em sessão de trabalho de 2026-10-22 (RF23).

## RI19 — Página pública "Acompanhe sua bagagem"

**Descrição:** A página aberta pelo link de acompanhamento (RF24) não exige login e deve funcionar bem no celular. Mostra o nome da empresa (identidade visual do tenant, RF15, quando houver), o número do BDO, a etapa da entrega (viagem iniciada, a caminho, motorista no endereço — RD05), um mapa com a posição atual do motorista e o destino, e a hora da última atualização da posição, atualizando-se sozinha em intervalos curtos. Sem posição recente, avisa há quanto tempo o motorista não atualiza a posição, sem esconder o mapa. Encerrada a tentativa, mostra só "Entregue" ou "Não foi possível entregar nesta tentativa" (com a janela de reagendamento, quando houver — RF22). Link inexistente mostra "Link de acompanhamento inválido". A página exibe a atribuição do OpenStreetMap (RNF09) e nunca mostra o nome completo, telefone ou e-mail do motorista.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF24, RN16).

## RI20 — Aviso de bagagem nova no aplicativo do motorista

**Descrição:** Com o aplicativo do motorista aberto em qualquer tela, um BDO novo recebido por e-mail (RF25) aparece como um aviso destacado no topo, "Nova bagagem para retirar no aeroporto", com o número do BDO e o atalho "Ver" para o painel, acompanhado de um sinal sonoro curto e de vibração; o aviso some ao ser fechado ou ao abrir o painel. Na Conta do motorista há o controle "Avisos de bagagem nova com o aplicativo fechado", que pede a permissão de notificações do aparelho e mostra o estado atual (ativados, desativados, bloqueados no navegador ou indisponíveis neste aparelho), com orientação de como liberar quando bloqueados. Ao tocar na notificação do sistema, o aplicativo abre no painel.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF25).

## RI21 — Registro da bagagem pelo celular do funcionário

**Descrição:** No celular, o funcionário abre "Registrar bagagem com etiqueta", fotografa a etiqueta com a câmera e, enquanto a foto é lida, o aparelho informa a posição. A tela de conferência mostra a foto, os campos lidos para corrigir (com o aviso dos que não foram lidos), de onde veio a localização (foto, aparelho ou nenhuma) e o aeroporto sugerido com a distância, com a opção de escolher outro; sem localização, o aeroporto é escolhido na lista. "Registrar" exige número da etiqueta e aeroporto; "Descartar" apaga o rascunho. O início do funcionário lista os registros recentes da companhia e os rascunhos dele por conferir.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF27).

## RI22 — Registro da bagagem sem etiqueta pelo celular

**Descrição:** No início do funcionário, "Registrar bagagem sem etiqueta" abre a câmera; enviada a foto, a tela mostra a foto e um formulário de toques: tipo e sinais particulares em botões grandes com ícone, tamanho em três opções (P, M, G, com a medida de referência), cor em amostras coloridas com a sugerida pela foto já marcada e identificada como "sugerida pela foto", marca e observações em campos de texto, e o aeroporto como no RI21. "Registrar" exige tipo, tamanho, cor e aeroporto. Registrada, abre a etiqueta para imprimir: QR code, código SID em letras grandes, aeroporto, data, tipo, tamanho e cor, com o botão "Imprimir" (a impressão mostra só a etiqueta). Nos registros recentes, a bagagem sem etiqueta aparece pelo código SID com tipo e cor, e abre a etiqueta de novo.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF28).

## RI23 — Consulta das bagagens encontradas

**Descrição:** O administrador da companhia tem no menu "Bagagens encontradas" e "Busca nacional"; o funcionário chega às duas pelo seu início. A consulta mostra os filtros (aeroporto, de, até, tipo, tipo de volume, cor, situação e um campo de texto) e a lista em cartões, com o número da etiqueta ou o código SID, o aeroporto, a descrição curta e quem registrou e quando, 50 por página, e o botão "Exportar CSV" com os filtros da vez. O registro abre a ficha na tela: foto, dados ou descrição, mapa com o ponto do registro, coordenadas, aeroporto e autoria, com "Baixar ficha (PDF)" e, na sem etiqueta, "Etiqueta para imprimir". A busca nacional tem um campo para o número da etiqueta e mostra cada registro encontrado com a companhia, o aeroporto, a data e o mapa, destacando os da própria companhia, que abrem a ficha.

**Origem:** Definida em sessão de trabalho de 2026-10-28 (RF29).

## RI24 — Encaminhamento para entrega

**Descrição:** A ficha de uma bagagem registrada tem o botão "Encaminhar para entrega", que abre um painel com a empresa parceira, o número do processo, o passageiro (já preenchido pela etiqueta, quando houver), o endereço, o telefone e o e-mail. Encaminhada, a ficha mostra o quadro "Entrega" com a empresa, o processo, o passageiro, o endereço, a etapa e quem encaminhou e quando, com "Cancelar encaminhamento" enquanto a etapa for "Aguardando motorista". A consulta mostra a etapa de cada bagagem encaminhada. Sem empresa parceira, o botão avisa que a plataforma precisa ligar uma. Na área da plataforma, cada companhia tem "Empresas parceiras", com a lista das empresas de entrega para marcar.

**Origem:** Definida em sessão de trabalho de 2026-10-29 (RF30).

## RI25 — Página institucional

**Descrição:** A página inicial tem um cabeçalho fixo com a marca, "Entrar" e "Pedir demonstração", visíveis em toda a rolagem a partir de 360 px de largura. As seções seguem uma linha que leva a mala da esteira do aeroporto até a porta do passageiro, avançando com a rolagem: o problema, a jornada (registro na companhia, encaminhamento, motorista, acompanhamento pelo passageiro, comprovante e fechamento, cada parada com uma tela do app), para quem é (empresa de entrega e companhia aérea, em abas no celular), os diferenciais, como começar e o pedido de demonstração, onde a mala chega com o selo "Entregue". Visual escuro com as cores do app; animações desligadas com a preferência de movimento reduzido; textos em pt, es e en; aviso de uso dos dados do formulário no rodapé.

**Origem:** Definida em sessão de trabalho de 2026-10-30 (RF31).

## RI27 — Conferência da etiqueta

**Descrição:** O quadro de malas da retirada e da entrega mostra uma linha por mala, com a etiqueta do BDO, o botão "Ler código de barras", o campo para digitar o número e "Não consigo ler a etiqueta". O número lido vai para a mala que o espera, em qualquer ordem. Etiqueta diferente aparece nas cores de erro, sempre com texto, mostrando a esperada e a lida, com a escolha do motivo ou "Ler de novo". Sem câmera ou sem permissão, a digitação continua disponível. Sem internet, o quadro usa a cópia guardada no aparelho (só números de BDO e de etiqueta); sem cópia, não aparece e não bloqueia a etapa. A ficha da companhia tem "Conferência da etiqueta" no quadro da entrega.

**Origem:** Definida em sessão de trabalho de 2026-12-26, a partir das respostas da ANAC aos pedidos de informação e dos guias públicos da IATA sobre a Resolução 753.
