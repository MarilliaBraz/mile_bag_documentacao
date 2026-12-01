---
title: "MILEBAG"
subtitle: "Gestão de Última Milha de Bagagens"
author:
  - "Faculdade SENAI FATESG"
  - "Curso Superior de Tecnologia em Análise e Desenvolvimento de Sistemas"
  - "Marillia Braz Neves Brito"
date: "Goiânia, 2026"
lang: "pt-BR"
---

<!-- Cópia em Markdown gerada a partir de Projeto_de_software_-_ADS.docx (versão 1.1, 01/12/2026). -->

## 1 INTRODUÇÃO

O extravio temporário de bagagens é uma ocorrência rotineira no transporte aéreo. Quando a mala não embarca no mesmo voo do passageiro, a companhia aérea registra a irregularidade no WorldTracer, sistema padrão da IATA (International Air Transport Association), e assume a obrigação de devolvê-la no endereço indicado. Localizada e liberada a bagagem, a devolução domiciliar é executada por empresas de entrega, tanto de grande porte quanto locais, que terceirizam o serviço dos motoristas, mantêm esses motoristas em base nos aeroportos e operam sob contrato com uma ou mais companhias.

### 1.1 Tema e delimitação do estudo

Este trabalho tem como tema o desenvolvimento de um sistema web, no modelo SaaS (Software as a Service) multi-tenant, para a gestão da última milha da devolução de bagagens extraviadas no transporte aéreo brasileiro.

O estudo delimita-se ao trecho operacional que se inicia quando a companhia aérea localiza e libera a bagagem irregular e se encerra na entrega comprovada ao passageiro, executado por empresas de entrega domiciliar. Inclui-se também o registro, pela companhia aérea, das bagagens encontradas que ainda não reencontraram o dono, hoje divulgadas por fotografias em grupos de WhatsApp. Ficam fora do recorte as etapas anteriores da cadeia (check-in, manuseio em solo e o rastreio da bagagem perdida no WorldTracer), bem como o tratamento de indenizações e a relação contratual entre passageiro e transportador aéreo.

Do ponto de vista da área de conhecimento, o estudo situa-se no campo da Engenharia de Software aplicada à logística de última milha, compreendendo o levantamento de requisitos, a modelagem, o projeto arquitetural e o desenvolvimento de uma aplicação web. A escolha do modelo SaaS multi-tenant é, em si, uma decisão arquitetural do projeto: uma única instância da aplicação atende simultaneamente a várias empresas de entrega (os tenants), com isolamento lógico dos dados, parametrização própria e ciclo de vida independente para cada uma delas.

### 1.2 Problema

No cenário brasileiro, a ordem de entrega chega à empresa terceirizada por dois canais: o telex do WorldTracer, enviado por e-mail à caixa de entrada da própria empresa, e o mesmo documento impresso no balcão da companhia aérea, conhecido no setor como BDO (Baggage Delivery Order), o impresso funciona, na prática, como confirmação física e reforço para quando o canal digital falha ou atrasa. Mesmo quando o BDO já chega digitalizado por e-mail, nenhuma ferramenta hoje disponível o registra automaticamente: alguém da equipe ainda lê o e-mail e digita os dados manualmente. A partir daí, a operação segue um de dois caminhos. Parte das empresas repassa o BDO a um aplicativo de gestão de atividades em campo adaptado à operação, que acompanha a execução da entrega, mas não atende a parte financeira: a apuração do pagamento dos motoristas continua em planilhas. As demais nem usam aplicativo, e a operação inteira é registrada pelo WhatsApp, com fotografias e planilhas. Em ambos os casos, os dados do passageiro e o endereço são redigitados; a quilometragem é consultada avulsamente em aplicativos de mapa; e a apuração do que se deve pagar a cada motorista é remontada manualmente ao final de cada período. Onde não há aplicativo, o comprovante de entrega circula ainda como fotografia solta em grupos de mensagem.

Há também um problema anterior à entrega: as bagagens encontradas que não reencontraram o dono são fotografadas e enviadas a um grupo de WhatsApp, na expectativa de que alguém as reconheça. A informação se perde no fluxo das conversas, não é pesquisável e não fica vinculada a nenhum registro, o que retarda a devolução.

Três consequências decorrem desse arranjo. A primeira é o retrabalho e o erro na entrada de dados, que se propagam até a prestação de contas à companhia aérea. A segunda é a ausência de rastreabilidade do cálculo: como a quilometragem usada no pagamento não fica registrada junto à viagem, a divergência entre o valor apurado pela empresa e o esperado pelo motorista é recorrente e insolúvel. A terceira é a fragilidade da prova de entrega, exigida pela contratante em caso de contestação e cada vez mais relevante diante da Resolução 753 da IATA, que determina o rastreamento da bagagem em todas as etapas, inclusive na devolução ao passageiro.

Há ainda um problema de acesso à tecnologia, que se apresenta de forma diferente em cada perfil de empresa. As empresas que executam esse serviço no Brasil vão das de grande porte às locais; em comum, terceirizam o serviço dos motoristas. As que já usam aplicativo têm a etapa de campo resolvida, mas continuam sem ferramenta para a etapa documental e financeira. As que não usam, em geral sem estrutura de tecnologia da informação própria, não teriam como sustentar uma solução instalada individualmente, com licenciamento por implantação.

**Pergunta que orienta a investigação:** como projetar uma aplicação web em modelo SaaS multi-tenant capaz de digitalizar o trecho de última milha da devolução de bagagens, da liberação pela companhia aérea à entrega comprovada, atendendo simultaneamente a múltiplas empresas de entrega, com isolamento de dados, parametrização independente e custo de adoção viável para operadores de diferentes portes?

### 1.3 Objetivos

#### 1.3.1 Objetivo geral

Desenvolver uma aplicação web, em arquitetura SaaS multi-tenant, para a gestão da última milha da devolução de bagagens extraviadas, cobrindo o ciclo que vai da liberação da bagagem pela companhia aérea até a comprovação documental da entrega ao passageiro e o consequente fechamento financeiro da operação.

#### 1.3.2 Objetivos específicos

- Levantar os requisitos funcionais e não funcionais do processo de devolução domiciliar junto a empresas de entrega e motoristas atuantes no setor;

- Analisar as soluções já disponíveis no mercado, em especial o AtivMob, utilizado por empresas que prestam esse serviço, identificando as lacunas funcionais que justificam a proposta;

- Definir a estratégia de multi-tenancy, o modelo de isolamento de dados entre tenants e o processo de onboarding de novas empresas assinantes;

- Modelar o domínio da devolução de bagagens em diagramas de classe e no modelo de dados relacional, incorporando o discriminador de tenant;

- Projetar e implementar a entrada do BDO sem integração com a companhia aérea, pela leitura do telex do WorldTracer recebido por e-mail ou incluído pela empresa no painel;

- Implementar o cálculo de distância, rota e pedágio por meio de serviço de mapas, com registro do trajeto percorrido, que serve de base ao pagamento;

- Implementar o registro do comprovante de entrega com fotografia, data, hora e geolocalização;

- Implementar o motor de tarifas parametrizável por tenant, por motorista e por região, e a emissão automática dos relatórios periódicos de pagamento e de reembolso de pedágios;

- Validar a solução por meio de teste piloto em operação real e avaliar os resultados frente aos critérios de sucesso definidos.

### 1.4 Justificativa

A escolha do tema se justifica pela distância entre as ferramentas hoje disponíveis e a forma como a operação brasileira efetivamente acontece.

No mercado nacional já existe o AtivMob, plataforma de registro e gestão de atividades em campo (entregas, coletas, visitas e inspeções) efetivamente utilizada por empresas que prestam o serviço de devolução de bagagens. Trata-se de solução madura na camada de campo: caixa de atividades do motorista, rastreamento em tempo real, foto de comprovante na baixa, registro de ocorrências, formulários configuráveis e vínculo do usuário por convite do administrador. No plano internacional, a SITA oferece o WorldTracer Bag Delivery Service, que recebe eletronicamente a ordem de entrega da companhia aérea e mantém aplicativo do motorista com assinatura de recebimento.

Nenhuma das duas soluções, contudo, cobre o trecho aqui delimitado de ponta a ponta. O WorldTracer BDS pressupõe integração eletrônica direta com o sistema da companhia aérea, condição que raramente se verifica na relação com o operador brasileiro de entrega, seja ele de grande porte ou local: ele recebe o BDO passivamente, por e-mail ou impresso no balcão, sem acesso à API da companhia aérea. O AtivMob, por ser uma plataforma horizontal de atividades, não interpreta o telex do WorldTracer nem lê automaticamente o e-mail em que ele chega, não conhece a figura da bagagem carona, não aplica tabelas de tarifa negociadas caso a caso e não produz o fechamento financeiro do período. O resultado prático é conhecido: a empresa digitaliza a etapa de campo e mantém, em paralelo, as mesmas planilhas de sempre para a etapa documental e financeira. As empresas que não adotaram aplicativo algum seguem com toda a operação no WhatsApp e em planilhas.

A originalidade da proposta está no recorte e no modelo de entrega. No recorte, porque o Milebag não pretende ser mais um gestor genérico de atividades, e sim um sistema verticalizado no domínio da bagagem irregular, aderente ao documento que a companhia aérea de fato entrega ao operador no Brasil. No modelo, porque a arquitetura multi-tenant permite que empresas de qualquer porte assinem o serviço e comecem a operar em poucas horas, inclusive as locais, que não sustentariam uma implantação dedicada, compartilhando a mesma infraestrutura sem compartilhar dados. A proposta atende aos dois perfis de operação: quem já usa aplicativo passa a ter uma experiência completamente diferente, que vai até o fechamento financeiro; quem ainda opera pelo WhatsApp percebe uma grande diferença em organização e comodidade. A atualidade do tema, por fim, é reforçada pela exigência regulatória de rastreamento da devolução e pela consolidação do modelo SaaS como forma predominante de distribuição de software corporativo.

### 1.5 Procedimentos metodológicos

Quanto à natureza, a pesquisa é aplicada; quanto aos objetivos, exploratória e descritiva; quanto ao procedimento, caracteriza-se como pesquisa-desenvolvimento, com estudo de caso em uma empresa de entrega domiciliar de bagagens sediada em Goiânia. O processo seguiu as seis etapas da pesquisa em ciência do design de Peffers et al. (2007): a identificação do problema, por entrevistas semiestruturadas com a administração e com motoristas, observação da operação no aeroporto, análise documental de BDOs e um questionário respondido por três entregadores em setembro de 2026, tratado como sondagem inicial em razão da amostra; a definição dos objetivos, em requisitos funcionais e não funcionais, regras de negócio e histórias de usuário; o projeto e o desenvolvimento, com diagrama de classes, modelo de dados com o identificador da empresa em cada tabela, protótipos das cinco telas centrais do motorista e implementação incremental; a demonstração, no percurso completo em homologação de 24 e 25 de outubro e no teste de ponta a ponta de 22 de novembro de 2026; a avaliação, por testes automatizados e sessões de uso com motoristas; e a comunicação, por atas datadas, pela documentação dos repositórios e por artigo científico.

Cada história de usuário recebeu especificação, plano e lista de tarefas antes do código, e cada mudança foi integrada por pedido de mesclagem (pull request) em repositórios separados para o servidor, a aplicação web, a infraestrutura e a documentação. Toda alteração passa primeiro pelo ambiente de homologação e só depois vai para a produção. As mudanças de escopo e de regra de negócio surgidas nos testes foram registradas como solicitações de mudança e avaliadas pela gerente do projeto. Assistentes de inteligência artificial foram usados como apoio à programação e à revisão do texto, e todo o conteúdo foi conferido pela autora.

As sessões de uso do aplicativo do motorista foram feitas com três taxistas que também fazem entregas de bagagens, em 22 e 23 de novembro de 2026, no ambiente de homologação e com BDOs de teste. Os participantes autorizaram a gravação e o uso anônimo das falas; em duas sessões, o participante comentou em voz alta o que fazia, à maneira do método de pensar em voz alta usado em avaliações de usabilidade de aplicativos móveis (Santoso et al., 2024). Os resultados estão na seção 9.

## 2 ESCOPO DO PROJETO

### 2.1 Situação atual

O processo em estudo começa quando a companhia aérea localiza a bagagem irregular, confirma sua chegada ao aeroporto de destino e a libera para devolução, emitindo o BDO. A partir desse ponto, a empresa terceirizada assume a responsabilidade operacional: retira as malas, organiza as rotas do dia, executa os deslocamentos, entrega ao passageiro e devolve à contratante a comprovação do serviço prestado.

Hoje, esse trecho é conduzido sem sistema próprio. O BDO chega por e-mail à caixa de entrada da empresa terceirizada e, em paralelo ou como reforço, impresso no balcão do aeroporto, mas em nenhum dos dois casos os dados são aproveitados automaticamente: alguém ainda lê o e-mail ou o papel e digita os campos em planilhas. Daí em diante, há dois cenários. Parte das empresas do setor repassa o BDO ao AtivMob, adaptado para padronizar a baixa da atividade e o rastreamento em campo, o que resolve a visibilidade da execução, mas mantém intactos os dois gargalos administrativos: a entrada dos dados do BDO continua manual, mesmo quando o documento já chega em formato digital, e a apuração do pagamento permanece fora do sistema, porque o aplicativo não atende a parte financeira. As demais empresas não usam aplicativo algum e registram toda a operação pelo WhatsApp, com fotos e planilhas: os endereços são digitados em planilhas, as rotas são montadas pela experiência do motorista e os comprovantes trafegam como fotografias nas conversas.

Do lado da companhia aérea, as bagagens encontradas que ainda não reencontraram o dono são fotografadas e enviadas a um grupo de WhatsApp. Não há cadastro pesquisável dessas malas nem vínculo entre a foto e a entrega que virá depois.

Não existe, nesse cenário, um registro único e auditável que ligue a bagagem encontrada, o documento emitido pela companhia aérea, o percurso efetivamente realizado, a prova de entrega e o valor pago ao motorista. É essa cadeia que o projeto se propõe a fechar.

### 2.2 Objetivos do sistema

#### 2.2.1 Digitalizar a entrada da ordem de entrega

Substituir a digitação manual pela leitura do telex do WorldTracer, que é a forma em que o BDO chega à empresa. O telex é lido automaticamente quando chega à caixa de e-mail da empresa assinante (RF21) ou quando a empresa o cola ou digita no painel, e o BDO também pode chegar pronto, encaminhado pela companhia aérea parceira (RF30). A proposta inicial previa fotografar o BDO e ler a imagem por reconhecimento óptico de caracteres, mas o leitor não reconhecia o formato do telex real, e a captura por foto foi substituída em 21/11/2026 (CR-08).

#### 2.2.2 Tornar o cálculo do pagamento auditável

Reconstruir, ao longo da execução da viagem, o trajeto real percorrido (cálculos de rota e checkpoints de GPS), consolidando quilometragem de ida e volta, praças de pedágio e tempo estimado apenas no encerramento da entrega, de modo que o valor pago seja sempre reconstituível a partir desse trajeto registrado, e não de uma nova consulta ao serviço de mapas feita depois.

#### 2.2.3 Dar autonomia operacional ao motorista

Permitir a autoatribuição de qualquer BDO disponível (recebido por e-mail, incluído pela empresa no painel ou encaminhado pela companhia aérea), a escolha entre as rotas alternativas sugeridas pelo serviço de mapas ou o traçado de rota própria, e o registro de ocorrências padronizadas quando a entrega não se concretiza.

#### 2.2.4 Comprovar a entrega ao passageiro

Encerrar o ciclo apenas mediante registro do comprovante de entrega com fotografia do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas, disponibilizando esse conjunto para prestação de contas à companhia aérea.

#### 2.2.5 Operar como serviço multiempresa

Atender, em uma única instância da aplicação, a diversas empresas de entrega, cada uma com seus motoristas, bases aeroportuárias, contratos e tabelas de tarifa, sem que os dados de uma sejam acessíveis a outra e sem necessidade de implantação dedicada.

### 2.3 Análise das soluções existentes no mercado

O levantamento identificou três categorias de solução concorrentes ou parcialmente concorrentes: a plataforma vertical da própria indústria aérea (WorldTracer BDS), as plataformas horizontais de gestão de atividades em campo, categoria em que se destaca o AtivMob, por já ser utilizado pelas empresas do setor, e as plataformas genéricas de last mile, voltadas ao comércio eletrônico.

Quadro 1: Comparativo entre as soluções de mercado e o Milebag

| Característica                       | AtivMob                               | WorldTracer BDS (SITA)                 | Milebag (proposto)                 |
|--------------------------------------|---------------------------------------|----------------------------------------|------------------------------------|
| Origem da ordem de serviço           | Cadastro manual ou integração pontual | Integração eletrônica com a cia. aérea | Foto do BDO impresso com OCR       |
| Leitura do telex WorldTracer         | Não possui                            | Não se aplica (dado nativo)            | Sim, com conferência assistida     |
| Verticalização no domínio bagagem    | Não (plataforma horizontal)           | Sim                                    | Sim                                |
| Rastreamento em tempo real           | Sim                                   | Sim                                    | Sim                                |
| Comprovante de entrega (POD)         | Sim                                   | Sim                                    | Sim, com foto e geolocalização     |
| Registro de ocorrências              | Sim, configurável                     | Sim                                    | Sim, com reabertura do BDO         |
| Modo offline                         | Sim                                   | Parcial                                | Sim, com sincronização automática  |
| Tarifa por motorista e região        | Não                                   | Não                                    | Sim, parametrizável por tenant     |
| Bagagem carona                       | Não                                   | Não                                    | Sim, com km complementar           |
| Fechamento financeiro do período     | Não                                   | Não                                    | Sim, entregas e pedágios separados |
| Modelo de entrega                    | Assinatura                            | Contrato com associados IATA           | SaaS multi-tenant por assinatura   |
| Autonomia de configuração do cliente | Parcial                               | Baixa                                  | Alta (parametrização por tenant)   |

Duas conclusões orientam o projeto. A primeira é funcional: o diferencial defensável não está em rastrear motoristas (função já bem resolvida pelo AtivMob), mas em ligar o documento da companhia aérea ao pagamento do motorista dentro de um mesmo sistema. A segunda é arquitetural: como o AtivMob não expõe API pública documentada e, ainda que expusesse, não cobriria as camadas documental e financeira, optou-se por replicar nativamente as boas práticas de campo já consagradas por ele, evitando dependência de terceiro em um processo central da operação.

### 2.4 Modelo SaaS multi-tenant adotado

No Milebag, cada empresa terceirizada de entrega constitui um tenant. Todos os tenants são atendidos por uma única instância da aplicação e por um único banco de dados, no qual as tabelas do domínio carregam um discriminador de propriedade e o isolamento é imposto por políticas de segurança em nível de linha (Row Level Security), ativadas a partir da identidade do tenant contida no token de autenticação.

Quadro 2: Estratégias de isolamento em aplicações multi-tenant

| Estratégia                       | Descrição                                                             | Vantagens                                                            | Motivo da não adoção                                                                            |
|----------------------------------|-----------------------------------------------------------------------|----------------------------------------------------------------------|-------------------------------------------------------------------------------------------------|
| Banco por tenant                 | Uma base de dados isolada para cada empresa                           | Isolamento físico e restauração individual                           | Custo e esforço de manutenção multiplicados a cada assinante, inviáveis para as empresas locais |
| Esquema por tenant               | Base única com um schema por empresa                                  | Bom isolamento e migração controlada                                 | Degradação da manutenção conforme cresce o número de tenants                                    |
| Tabelas compartilhadas (adotada) | Base e esquema únicos, com coluna discriminadora e Row Level Security | Menor custo por tenant, atualização única e provisionamento imediato | \-                                                                                              |

São consequências diretas dessa decisão: o provisionamento de uma nova empresa não exige implantação de infraestrutura, apenas a criação do registro do tenant e o convite ao primeiro administrador; a evolução do sistema é aplicada simultaneamente a todos os assinantes; e o isolamento passa a ser responsabilidade explícita da camada de dados e da camada de autenticação, tornando-se requisito não funcional crítico, verificado por testes automatizados de vazamento entre tenants.

A parametrização por tenant abrange tabelas de tarifa, motivos de ocorrência, campos obrigatórios no formulário de baixa, bases aeroportuárias, companhias aéreas atendidas, periodicidade do fechamento e identidade visual dos relatórios. A comercialização prevê planos de assinatura diferenciados por número de motoristas ativos e volume mensal de BDOs processados.

### 2.5 Tecnologias utilizadas

Quadro 3: Tecnologias utilizadas no desenvolvimento

| Camada                      | Tecnologia                                                                             | Justificativa                                                                                                                                                                                                                                                                 |
|-----------------------------|----------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Linguagem do back-end       | Java 21 (LTS)                                                                          | Domínio prévio da desenvolvedora; tipagem forte, maturidade da plataforma e suporte de longo prazo                                                                                                                                                                            |
| Serviço de aplicação        | Spring Boot 3.3.4 (Spring MVC)                                                         | Arquitetura em camadas, injeção de dependências e filtros e interceptadores que permitem estabelecer o contexto de tenant a cada requisição                                                                                                                                   |
| Persistência                | Spring Data JPA com Hibernate                                                          | Mapeamento objeto-relacional e suporte a filtros aplicados de forma transversal às entidades do domínio                                                                                                                                                                       |
| Versionamento do banco      | Flyway                                                                                 | Migrações versionadas aplicadas de uma só vez a todos os tenants, coerentes com a base compartilhada                                                                                                                                                                          |
| Segurança                   | Spring Security com JWT contendo claim de tenant                                       | Autenticação, autorização por perfil e propagação da identidade do tenant a todas as camadas                                                                                                                                                                                  |
| Build e dependências        | Maven                                                                                  | Padronização do ciclo de compilação, testes e empacotamento                                                                                                                                                                                                                   |
| Aplicação web (back-office) | React 19 com TypeScript 6 e Vite                                                       | Domínio prévio da desenvolvedora; interface responsiva para o administrador do tenant e para o provedor, com tipagem estática nas regras de exibição de valores                                                                                                               |
| Aplicação do motorista      | Aplicação web progressiva (PWA) em React                                               | Instalável no dispositivo, com acesso à câmera e ao GPS e armazenamento local para operação offline, sem custo de publicação em lojas                                                                                                                                         |
| Banco de dados              | PostgreSQL 16                                                                          | Integridade referencial e Row Level Security nativo, base do isolamento entre tenants                                                                                                                                                                                         |
| Leitura de etiquetas        | ZXing e Tesseract OCR 5 (Tess4J)                                                       | Leitura do código de barras e do texto da etiqueta das bagagens encontradas, no próprio servidor. O BDO deixou de ser lido por OCR: o telex é interpretado diretamente (CR-08)                                                                                                |
| Rotas e pedágios            | Valhalla sobre dados do OpenStreetMap; endereços pelo Nominatim e pela BrasilAPI (CEP) | Rotas alternativas, quilometragem e tempo sem custo por requisição, com o Valhalla no próprio servidor; trechos com pedágio identificados pela rota e valores da tabela de praças de cada tenant. O Nominatim usado é o servidor público, limitado a uma consulta por segundo |
| Armazenamento de imagens    | Volume Docker no servidor, com prefixo por tenant                                      | Segregação das fotos da retirada, dos comprovantes, das bagagens encontradas e dos logotipos, com acesso encapsulado em repositório que permite trocar por armazenamento de objetos compatível com S3                                                                         |
| Relatórios                  | Apache PDFBox                                                                          | Emissão dos relatórios periódicos de entregas e de pedágios com identidade visual por tenant                                                                                                                                                                                  |
| Testes                      | JUnit 5, Mockito, Testcontainers e Playwright                                          | Testes unitários, de integração e de isolamento entre tenants contra instância real do PostgreSQL, e teste de ponta a ponta no navegador                                                                                                                                      |
| Documentação da API         | OpenAPI (Springdoc)                                                                    | Especificação gerada a partir do código, atendendo ao requisito de API documentada                                                                                                                                                                                            |
| Mensagens ao passageiro     | API de bots do Telegram e e-mail (Google Workspace)                                    | Conversa vinculada à entrega sem conta do passageiro no sistema; o Telegram não cobra por mensagem                                                                                                                                                                            |
| Notificações                | Web Push com chaves VAPID                                                              | Aviso de BDO novo ao motorista mesmo com o aplicativo fechado (HU32)                                                                                                                                                                                                          |
| Infraestrutura              | Contêineres Docker com proxy Caddy e HTTPS do Let’s Encrypt, em VPS da KingHost        | Ambiente padronizado e implantação reprodutível, com homologação e produção separadas no mesmo servidor                                                                                                                                                                       |

### 2.6 Delimitação do escopo do sistema

Não integram esta versão: integração eletrônica direta com os sistemas das companhias aéreas; emissão de documentos fiscais; processamento de cobrança automática das assinaturas por meio de gateway de pagamento; roteirização automática com otimização de múltiplas paradas; aplicativo destinado ao passageiro final; e tratamento de indenizações por extravio definitivo, matéria alheia ao trecho operacional delimitado.

## 3 TAP: TERMO DE ABERTURA DO PROJETO

### 3.1 IDENTIFICAÇÃO DO PROJETO

**Nome do Projeto:** Milebag – Gestão de Última Milha de Bagagens

**Código/ID do Projeto:** MLB-2026-01

**Cliente/Organização:** Mile Hub, empresa de entrega domiciliar de bagagens sediada em Goiânia (GO), participante do estudo de caso; no modelo SaaS, as demais empresas de entrega assinantes do serviço.

**Patrocinador (Sponsor):** Mile Hub (empresa parceira), representada por Inácio Brito.

**Gerente do Projeto:** Marillia Braz Neves Brito

**Equipe do Projeto:**

- Marillia Braz Neves Brito – Gerente do projeto, analista e desenvolvedora full-stack (back-end, front-end e banco de dados).

- Professor(a) orientador(a) – Orientação técnica e acadêmica.

- Administração da empresa parceira – Fornecimento de requisitos e validação das regras de negócio.

- Motoristas da empresa parceira – Validação em campo e teste de usabilidade.

**Data de Início:** 10/08/2026

**Data Prevista de Término:** 07/12/2026

**Versão do Documento:** 1.1

**Histórico de versões:**

| Versão | Data       | Alteração                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  | Aprovação                                                                 |
|--------|------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------|
| 1.0    | 10/08/2026 | Versão inicial                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             | —                                                                         |
| 1.1    | 01/12/2026 | Companhias aéreas passam a usar o sistema: cadastro das companhias e dos funcionários, registro de bagagens encontradas com e sem etiqueta, consulta e encaminhamento para entrega (RF26 a RF30, HU33 a HU37). Novos requisitos de reagendamento, alerta de emergência, link “Acompanhe sua bagagem”, aviso de BDO novo, página institucional e correção dos dados do passageiro (RF22 a RF25, RF31, RF32, HU28 a HU32, HU38) e de estabilidade e bateria (RNF11). RF17 a RF20 passam a constar da especificação. Mensagens ao passageiro por Telegram, no lugar do WhatsApp. Revisão de 16/11/2026: perfis das empresas de entrega (grandes e locais, com e sem aplicativo) e registro das bagagens encontradas. CR-08: a captura do BDO por fotografia (RF01, HU01) foi substituída pela inclusão do BDO pela empresa no painel; o recebimento por e-mail (RF21) continua. Atualização com os dados do sistema em 01/12/2026: metodologia (1.5), tecnologias (2.5 e 3.11), premissas, restrições e dependências (3.9), riscos (3.10), orçamento realizado de R\$ 62,36 por mês (3.12), ambiente de produção na VPS da KingHost (7), descrição do desenvolvimento com os testes e as sessões com motoristas (9), considerações finais (10) e referências. Critérios de sucesso (3.13) da leitura do BDO e do custo ajustados à CR-08 e ao orçamento realizado. | Gerente do projeto (CR-08 em 21/11/2026); aceite do patrocinador pendente |

### 3.2 CONTEXTO E JUSTIFICATIVA

O extravio temporário de bagagens é ocorrência rotineira no transporte aéreo. Quando a mala não embarca no mesmo voo do passageiro, a companhia aérea registra a irregularidade no WorldTracer, sistema padrão da IATA, e assume a obrigação de devolvê-la no endereço indicado. Localizada e liberada a bagagem, a devolução domiciliar é executada por empresas de entrega, de grande porte ou locais, que terceirizam o serviço dos motoristas, mantêm esses motoristas em base nos aeroportos e operam sob contrato com uma ou mais companhias.

No cenário brasileiro, a ordem de entrega chega à empresa terceirizada por dois canais: o telex do WorldTracer, enviado por e-mail à caixa de entrada da própria empresa, e o mesmo documento impresso no balcão da companhia aérea, conhecido no setor como BDO (Baggage Delivery Order), o impresso funciona, na prática, como confirmação física e reforço para quando o canal digital falha ou atrasa. Mesmo quando o BDO já chega digitalizado por e-mail, nenhuma ferramenta hoje disponível o registra automaticamente: alguém da equipe ainda lê o e-mail e digita os dados manualmente. A partir daí, parte das empresas repassa o BDO a um aplicativo de atividades em campo adaptado à operação, que não atende a parte financeira; as demais nem usam aplicativo e registram tudo pelo WhatsApp, com fotografias e planilhas. Em ambos os casos, os dados do passageiro e o endereço são redigitados; a quilometragem é consultada avulsamente em aplicativos de mapa; e a apuração do que se deve pagar a cada motorista é remontada manualmente ao final de cada período. Já as bagagens encontradas que não reencontraram o dono são fotografadas e enviadas a um grupo de WhatsApp, onde a informação se perde no fluxo das conversas.

Desse arranjo decorrem o retrabalho e o erro na entrada de dados, a ausência de rastreabilidade do cálculo do pagamento, a fragilidade da prova de entrega, exigida pela contratante em caso de contestação e cada vez mais relevante diante da Resolução 753 da IATA, e a demora na devolução das malas sem dono identificado. Soma-se a isso o problema de acesso à tecnologia: as empresas que executam esse serviço no Brasil vão das de grande porte às locais, todas com motoristas terceirizados; as que já usam aplicativo seguem sem ferramenta para o financeiro, e as que não usam, em geral sem estrutura de tecnologia da informação própria, não sustentariam uma solução instalada individualmente. O projeto Milebag propõe uma aplicação web em modelo SaaS multi-tenant que digitaliza esse trecho de última milha, ligando o documento emitido pela companhia aérea ao pagamento do motorista dentro de um mesmo sistema.

### 3.3 OBJETIVO DO PROJETO

Desenvolver uma aplicação web em arquitetura SaaS multi-tenant para a gestão da última milha da devolução de bagagens extraviadas, cobrindo o ciclo que se inicia na liberação da bagagem pela companhia aérea e se encerra na comprovação documental da entrega ao passageiro e no consequente fechamento financeiro quinzenal, atendendo simultaneamente a múltiplas empresas de entrega com isolamento de dados e parametrização independente.

O objetivo será considerado alcançado quando o sistema estiver implantado e validado em teste piloto com uma empresa de entrega em operação real, até 7 de dezembro de 2026, conforme os critérios de sucesso definidos na seção 3.13.

### 3.4 BENEFÍCIOS ESPERADOS

- Eliminar a redigitação dos dados do passageiro e do endereço, reduzindo o retrabalho e o erro na entrada de dados.

- Tornar o cálculo do pagamento auditável, por meio do congelamento da quilometragem e dos pedágios no início da viagem.

- Encerrar a divergência recorrente entre o valor apurado pela empresa e o esperado pelo motorista.

- Fortalecer a prova de entrega, com fotografia, identificação do recebedor, data, hora e geolocalização.

- Centralizar em um único registro o documento da companhia aérea, o percurso realizado, o comprovante e o valor pago.

- Reduzir o tempo de apuração do fechamento quinzenal de pagamentos e de reembolso de pedágios.

- Tirar do grupo de WhatsApp o registro das bagagens encontradas sem dono identificado, tornando-as pesquisáveis no cadastro da companhia aérea e na busca nacional.

- Viabilizar o acesso de empresas de qualquer porte à solução, sem implantação dedicada: quem já usa aplicativo ganha a camada documental e financeira que faltava; quem opera pelo WhatsApp ganha organização e comodidade desde o primeiro dia.

### 3.5 ESCOPO DE ALTO NÍVEL

**Incluído no projeto**

- Cadastro de empresas assinantes (tenants), planos, assinaturas e usuários.

- Recebimento automático do BDO por e-mail e inclusão do BDO pela empresa no painel; a captura por fotografia, com OCR, foi substituída na versão 1.1 (CR-08).

- Autoatribuição da entrega pelo motorista, entre os BDOs disponíveis.

- Cálculo de rota, quilometragem, tempo e pedágios por serviço de mapas, com escolha de rota alternativa ou própria.

- Registro do trajeto real percorrido (rota recalculável durante a execução mais checkpoints de GPS), consolidado no encerramento como base do pagamento.

- Tratamento de bagagem carona, com cobrança apenas da quilometragem complementar.

- Registro do comprovante de entrega (POD) com foto, recebedor, data, hora e geolocalização.

- Registro de ocorrências padronizadas e reabertura do BDO quando a entrega não se concretiza.

- Motor de tarifas parametrizável por tenant, por motorista e por região.

- Cadastro de praças de pedágio e respectivos valores, utilizados no cálculo do reembolso.

- Fechamento quinzenal com relatórios de pagamento de entregas e de reembolso de pedágios.

- Aplicação do motorista em modo offline, com sincronização automática.

- Conferência e correção, pelo motorista, do próprio relatório quinzenal antes do fechamento.

- Painel de entregas do dia do motorista, com contador de pendentes.

- Registro de marcos de progresso da entrega (a caminho, chegada), com aviso automático ao passageiro.

- Troca de mensagens entre motorista e passageiro sobre a entrega, por Telegram e/ou e-mail, incluindo avisos automáticos de status.

- Ligação direta ao passageiro a partir da tela da entrega.

- Reagendamento da entrega, com a janela de data e horário combinada com o passageiro.

- Alerta de emergência do motorista para a empresa, com a posição dele e ligação direta para o 190.

- Link “Acompanhe sua bagagem”, para o passageiro ver a posição do motorista durante a viagem, sem conta no sistema.

- Aviso sonoro aos motoristas quando chega um BDO novo.

- Correção dos dados do passageiro de um BDO já registrado, com motivo obrigatório e histórico.

- Cadastro das companhias aéreas e de seus funcionários, com registro das bagagens encontradas (com e sem etiqueta), consulta, ficha, busca nacional pela etiqueta e encaminhamento da bagagem para entrega por uma empresa parceira.

- Página institucional, com pedido de demonstração.

**Fora do escopo**

- Integração eletrônica direta com os sistemas das companhias aéreas.

- Emissão de documentos fiscais.

- Cobrança automática das assinaturas por meio de gateway de pagamento.

- Roteirização automática com otimização de múltiplas paradas.

- Atendimento amplo ao passageiro final (call center, avaliação do motorista pelo passageiro, conta de usuário para o passageiro); a troca de mensagens vinculada a uma entrega específica (RF17) é a única exceção viabilizada, decidida em sessão de trabalho de 2026-09-08.

- Tratamento de indenizações por extravio definitivo.

- Etapas anteriores da cadeia (check-in, manuseio em solo e rastreio da bagagem perdida no WorldTracer).

### 3.6 REQUISITOS DE ALTO NÍVEL

| ID    | Requisito                                                                  | Descrição                                                                                                                                                                                                                      |
|-------|----------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| RF01  | Capturar imagem do BDO (via de contingência) · substituído na v1.1 (CR-08) | O sistema deverá permitir o registro do BDO por fotografia, com extração automática dos campos do padrão WorldTracer e tela de conferência obrigatória, para quando o recebimento automático (RF21) falhar ou atrasar.         |
| RF02  | Autoatribuir a entrega                                                     | O motorista deverá poder atribuir a si mesmo qualquer BDO disponível (recebido por e-mail, RF21, incluído pela empresa no painel ou encaminhado pela companhia aérea, RF30).                                                   |
| RF03  | Calcular a rota da entrega                                                 | O sistema deverá calcular distância, tempo e trechos com pedágio por meio de serviço de rotas de código aberto sobre dados do OpenStreetMap, permitindo a escolha de rota alternativa ou o traçado de rota própria.            |
| RF04  | Registrar o trajeto real da viagem                                         | O sistema deverá permitir o recálculo livre da rota durante a execução e registrar o trajeto percorrido (cálculos de rota e checkpoints de GPS), consolidando quilometragem e pedágios no encerramento como base do pagamento. |
| RF05  | Vincular bagagem carona                                                    | O sistema deverá permitir vincular bagagens adicionais a uma entrega principal, remunerando apenas a quilometragem complementar.                                                                                               |
| RF06  | Registrar o comprovante de entrega                                         | O sistema deverá registrar foto do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas.                                                                                                       |
| RF07  | Registrar ocorrências de entrega                                           | O sistema deverá permitir registrar ocorrências padronizadas quando a entrega não se concretizar, com reabertura do BDO.                                                                                                       |
| RF08  | Configurar tabelas de tarifa                                               | O sistema deverá permitir configurar tarifas por tenant, por motorista e por região, incluindo valores fixos e por quilômetro.                                                                                                 |
| RF09  | Gerar o fechamento quinzenal                                               | O sistema deverá emitir relatórios periódicos de pagamento de entregas e de reembolso de pedágios.                                                                                                                             |
| RF10  | Gerenciar empresas assinantes                                              | O sistema deverá permitir o cadastro de empresas assinantes, planos e usuários, com convite ao primeiro administrador do tenant.                                                                                               |
| RF11  | Cadastrar praças de pedágio                                                | O sistema deverá permitir o cadastro das praças de pedágio e de seus valores por tenant, aplicados sempre em ida e volta.                                                                                                      |
| RNF01 | Isolar os dados entre tenants                                              | Os dados de uma empresa não poderão ser acessíveis a outra, com isolamento imposto em nível de linha no banco de dados.                                                                                                        |
| RNF02 | Operar sem conexão                                                         | A aplicação do motorista deverá operar sem conexão, sincronizando automaticamente quando a rede for restabelecida.                                                                                                             |
| RNF03 | Proteger o acesso e os dados pessoais                                      | Autenticação por token, autorização por perfil e tratamento dos dados pessoais do passageiro conforme a LGPD.                                                                                                                  |
| RNF04 | Utilizar a aplicação em campo                                              | A interface do motorista deverá ser utilizável em smartphone, durante a rota e com o mínimo de toques por entrega.                                                                                                             |
| RNF05 | Documentar a interface de programação                                      | A interface de programação deverá ser documentada em padrão OpenAPI.                                                                                                                                                           |

### 3.7 PRINCIPAIS ENTREGAS E MARCOS

| Entrega                  | Descrição                                                                                                            | Previsão   |
|--------------------------|----------------------------------------------------------------------------------------------------------------------|------------|
| Levantamento e modelagem | Entrevistas com administração e motoristas, análise de BDOs reais, requisitos, diagramas de classe e modelo de dados | 04/09/2026 |
| Protótipo e ambiente     | Protótipos de baixa fidelidade e ambiente de desenvolvimento em contêineres com banco, serviço de rotas e OCR locais | 18/09/2026 |
| MVP                      | Primeira versão funcional: captura do BDO com OCR, cálculo de rota e comprovante de entrega                          | 30/10/2026 |
| Módulo financeiro        | Motor de tarifas parametrizável, cadastro de pedágios e relatórios do fechamento quinzenal                           | 13/11/2026 |
| Teste piloto             | Validação em operação real e correções decorrentes                                                                   | 27/11/2026 |
| Entrega final            | Sistema implantado e documentação do trabalho concluída                                                              | 07/12/2026 |

### 3.8 STAKEHOLDERS PRINCIPAIS

| Stakeholder                     | Papel                                                                               | Interesse/Influência |
|---------------------------------|-------------------------------------------------------------------------------------|----------------------|
| Direção da Mile Hub (Inácio Brito)   | Patrocinador                                                                        | Alto                 |
| Administração / back-office     | Usuário principal                                                                   | Alto                 |
| Motoristas                      | Usuários em campo                                                                   | Alto                 |
| Companhias aéreas contratantes  | Destinatárias da prestação de contas e usuárias do cadastro de bagagens encontradas | Alto                 |
| Passageiro                      | Beneficiário final                                                                  | Médio                |
| Gerente do projeto              | Gestão e desenvolvimento                                                            | Alto                 |
| Faculdade SENAI FATESG          | Orientação e avaliação acadêmica                                                    | Alto                 |
| Provedores de serviços externos | Fornecedores de mapas, OCR e nuvem                                                  | Médio                |

### 3.9 PREMISSAS, RESTRIÇÕES E DEPENDÊNCIAS

**Premissas**

- A empresa parceira disponibilizará acesso à operação, a BDOs reais e aos motoristas para entrevistas e testes.

- A aplicação fica hospedada em servidor virtual privado (VPS) contratado na KingHost, com domínio próprio (milebag.com.br); a premissa inicial de usar uma máquina cedida pela empresa parceira foi abandonada na implantação.

- Os motoristas possuirão smartphone com câmera e receptor de GPS.

- Os BDOs recebidos seguirão o formato de telex do padrão WorldTracer.

- Haverá conectividade móvel na maior parte das rotas, sendo as interrupções tratadas pelo modo offline.

- Os dados do OpenStreetMap para Goiás e regiões atendidas terão cobertura viária suficiente para o cálculo de distâncias.

- Os valores das praças de pedágio serão informados pela empresa e mantidos por cadastro manual.

**Restrições**

- O projeto deverá ser executado entre 10 de agosto e 7 de dezembro de 2026, dentro do calendário acadêmico.

- Somente software de código aberto, sem licenças comerciais. O orçamento previsto era zero, mas a publicação do sistema exigiu domínio, VPS e contas de e-mail, ao custo de R\$ 62,36 por mês (seção 3.12).

- A equipe de desenvolvimento é composta por uma única integrante.

- As tecnologias limitam-se ao domínio prévio da desenvolvedora: Java 21, Spring Boot 3, React com TypeScript e PostgreSQL.

- O cálculo de rotas é executado no próprio servidor. A conversão de endereços em coordenadas usa o servidor público do Nominatim, cuja política de uso limita a aplicação a uma consulta por segundo (OpenStreetMap Foundation, 2026).

- Os dados do OpenStreetMap são licenciados em ODbL, exigindo atribuição visível nos mapas exibidos.

- Não haverá integração eletrônica com os sistemas das companhias aéreas.

- O tratamento dos dados pessoais dos passageiros deverá observar a LGPD.

**Dependências**

- Dados cartográficos do OpenStreetMap (extrato regional) para cálculo de rotas e distâncias.

- Motor de rotas Valhalla executado no próprio servidor.

- Servidor público do Nominatim, para localizar endereços, e BrasilAPI, para consultar o CEP.

- Tesseract e ZXing no servidor, para ler a etiqueta das bagagens encontradas.

- Banco de dados PostgreSQL 16 com Row Level Security.

- VPS na KingHost, domínio milebag.com.br no Registro.br e contas de e-mail do Google Workspace, usadas para enviar e receber mensagens.

- API de bots do Telegram, para a conversa com o passageiro.

- Disponibilidade da empresa parceira para a execução do teste piloto.

### 3.10 RISCOS INICIAIS

| Risco                                                                    | Probabilidade | Impacto | Resposta Inicial                                                                                                                                                                                                                                                                                                     |
|--------------------------------------------------------------------------|---------------|---------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Acurácia do OCR local inferior à de serviços comerciais                  | Alta          | Médio   | Pré-tratamento da imagem, treino do Tesseract com amostras do telex e conferência assistida obrigatória. Ocorrido: o OCR não reconheceu o formato do telex real, e a captura do BDO por foto foi substituída pela leitura direta do telex em 21/11/2026 (CR-08); o OCR ficou só na etiqueta das bagagens encontradas |
| Cobertura incompleta do OpenStreetMap em endereços do interior           | Média         | Médio   | Permitir ajuste manual do ponto de entrega e o traçado de rota própria pelo motorista                                                                                                                                                                                                                                |
| Indisponibilidade do servidor de hospedagem                              | Média         | Alto    | Aplicação em contêineres, com implantação reprodutível em qualquer máquina; backup diário do banco e dos arquivos, guardado por 14 dias no servidor e copiado para a máquina da desenvolvedora                                                                                                                       |
| Limite de uso do servidor público de geocodificação                      | Alta          | Médio   | Destino marcado no mapa pelo motorista é reaproveitado; instância própria de geocodificação ou cache dos endereços resolvidos previstos como trabalho futuro                                                                                                                                                         |
| Vazamento de dados entre tenants                                         | Baixa         | Alto    | Row Level Security e testes automatizados de isolamento em cada incremento                                                                                                                                                                                                                                           |
| Indisponibilidade de conexão durante as rotas                            | Alta          | Médio   | Operação offline com sincronização automática                                                                                                                                                                                                                                                                        |
| Resistência dos motoristas à adoção do aplicativo                        | Média         | Alto    | Envolver motoristas desde o levantamento e realizar testes de usabilidade                                                                                                                                                                                                                                            |
| Prazo de dezessete semanas com equipe de um único integrante             | Alta          | Alto    | Desenvolvimento iterativo com priorização do MVP e acompanhamento semanal                                                                                                                                                                                                                                            |
| Desatualização dos valores de pedágio cadastrados manualmente            | Média         | Baixo   | Registrar data de vigência de cada valor e revisá-los a cada fechamento                                                                                                                                                                                                                                              |
| Divergência entre a quilometragem calculada e a percebida pelo motorista | Média         | Médio   | Trajeto real registrado ao longo da execução, rota própria justificada e justificativa exigida quando o resultado final diverge muito da rota inicialmente sugerida                                                                                                                                                  |

### 3.11 RECURSOS E TECNOLOGIAS

Toda a pilha tecnológica é composta por software livre e de código aberto, sem licenças comerciais. Os únicos serviços pagos são a hospedagem, o domínio e o e-mail, descritos na seção 3.12.

**Equipe:** Uma desenvolvedora full-stack, acumulando a gerência do projeto, com orientação acadêmica da Faculdade SENAI FATESG.

**Front-end:** React 19 (MIT) com TypeScript 6 (Apache 2.0) e Vite (MIT), na mesma aplicação para o painel da empresa, a área da companhia aérea e o aplicativo do motorista; aplicação web progressiva com service worker gerado por Workbox (MIT), armazenamento local em IndexedDB por meio do Dexie.js (Apache 2.0) e mapas com Leaflet (BSD) sobre camadas do OpenStreetMap; textos em português, espanhol e inglês.

**Back-end:** Java 21 LTS na distribuição Eclipse Temurin (GPLv2 com Classpath Exception), Spring Boot 3.3.4, Spring Data JPA, Spring Security com JWT, Flyway Community e Maven, todos sob Apache 2.0. Em 01/12/2026, o banco tinha 65 migrações.

**Banco de dados:** PostgreSQL 16 (PostgreSQL License) com Row Level Security forçada e conta da aplicação sem privilégio de ignorar as políticas.

**OCR:** Tesseract OCR 5 (Apache 2.0), pelo Tess4J (Apache 2.0), e ZXing (Apache 2.0), usados para ler a etiqueta das bagagens encontradas. O BDO deixou de ser lido por OCR (CR-08).

**Rotas e distâncias:** Valhalla (MIT) executado no próprio servidor, sobre extrato do OpenStreetMap (ODbL) que cobre Goiás e as regiões de divisa com Minas Gerais, Mato Grosso e Mato Grosso do Sul. A conversão de endereços usa o servidor público do Nominatim, e o CEP é consultado na BrasilAPI. Os trechos com pedágio são identificados pela rota e os valores vêm da tabela de praças de cada tenant.

**Armazenamento de imagens:** Volume Docker no próprio servidor, com prefixo por tenant e acesso encapsulado por interface de repositório, o que permite migrar depois para armazenamento de objetos compatível com S3.

**Relatórios:** PDF gerado no servidor com Apache PDFBox (Apache 2.0), com a identidade visual de cada tenant.

**Infraestrutura:** Contêineres Docker Engine (Apache 2.0) orquestrados por Compose, com proxy reverso Caddy (Apache 2.0) e certificado TLS gratuito do Let’s Encrypt, em VPS da KingHost (seção 7). Homologação e produção rodam no mesmo servidor, com banco, arquivos e segredos separados.

**Testes:** JUnit 5 (EPL 2.0), Mockito (MIT) e Testcontainers (MIT) no servidor, Playwright (Apache 2.0) no teste de ponta a ponta e JaCoCo (EPL 2.0) para a cobertura, com documentação da API gerada por Springdoc OpenAPI (Apache 2.0).

**Mensagens e notificações:** API de bots do Telegram, sem custo por mensagem, e e-mail pelo Google Workspace, para a conversa com o passageiro e os avisos; Web Push (biblioteca web-push, MIT) para avisar o motorista de BDO novo.

**Ambiente de desenvolvimento:** Todo o back-end será desenvolvido no IntelliJ IDEA, distribuído desde a versão 2025.3 em edição única, com as funcionalidades da antiga Community Edition gratuitas para uso comercial e não comercial e código-fonte publicado sob Apache 2.0. O suporte avançado a Spring pertence à assinatura Ultimate e é dispensável no piloto, podendo ser suprido pela licença acadêmica gratuita da JetBrains ou pelo plugin Spring Explyt (Apache 2.0). O front-end será desenvolvido em VS Code ou VSCodium (MIT).

**Ferramentas:** Git com repositório em plano gratuito, Penpot (MPL 2.0) para prototipação, draw.io (Apache 2.0) para os diagramas e Bruno ou Hoppscotch (MIT) para testes de API.

**Licenciamento:** Nenhum componente exige pagamento de licença. Os componentes sob licenças recíprocas são usados como serviços ou bibliotecas separadas, sem incorporação de código ao produto, e os dados do OpenStreetMap são creditados nas telas de mapa conforme exige a ODbL (OpenStreetMap, 2026).

### 3.12 CRONOGRAMA E ORÇAMENTO MACRO

**Duração estimada:** Dezessete semanas, de 10 de agosto a 7 de dezembro de 2026.

**Principais fases**

1.  Levantamento de requisitos e modelagem – 4 semanas.

2.  Prototipação e preparação do ambiente em contêineres – 2 semanas.

3.  Desenvolvimento do MVP – 6 semanas.

4.  Motor de tarifas, pedágios e fechamento quinzenal – 2 semanas.

5.  Testes e teste piloto em operação real – 2 semanas.

6.  Ajustes, implantação e documentação – 1 semana.

**Orçamento estimado:** R\$ 0,00 previstos no início do projeto. Orçamento realizado: R\$ 62,36 por mês, ou R\$ 748,32 por ano, para publicar o sistema com domínio próprio, VPS na KingHost e contas de e-mail no Google Workspace. Continua sem licença comercial: toda a pilha é de código aberto.

**Principais custos**

- Licenças de software: R\$ 0,00 – toda a pilha é de código aberto.

- Hospedagem, domínio e e-mail: R\$ 62,36 por mês, somados – VPS na KingHost, domínio milebag.com.br e contas do Google Workspace.

- Leitura de etiquetas: R\$ 0,00 – Tesseract e ZXing executados no próprio servidor.

- Rotas, distâncias e geocodificação: R\$ 0,00 – Valhalla no próprio servidor e servidor público do Nominatim.

- Armazenamento de imagens: R\$ 0,00 – disco da VPS.

- Certificado TLS: R\$ 0,00 – Let’s Encrypt.

- Mensagens pelo Telegram: R\$ 0,00 – a API de bots não cobra por mensagem.

Na expansão comercial do serviço podem surgir outros custos, fora do escopo deste projeto: servidor maior, instância própria de geocodificação, backup externo e mais contas de e-mail.

### 3.13 CRITÉRIOS DE SUCESSO

- MVP implantado e disponível até 7 de dezembro de 2026.

- Leitura automática correta de, no mínimo, 90% dos campos obrigatórios do BDO a partir do telex do WorldTracer, em amostra de BDOs reais anonimizados.

- Cem por cento das entregas realizadas no piloto encerradas com comprovante registrado, contendo foto, recebedor, data, hora e geolocalização.

- Relatório quinzenal de pagamento gerado sem ajuste manual e coincidente com a apuração feita em planilha.

- Nenhuma ocorrência de acesso indevido a dados de outro tenant nos testes automatizados de isolamento.

- Redução do tempo de registro de uma ordem de entrega em relação ao processo manual atual.

- Índice de satisfação superior a 80% entre os usuários no teste de aceitação.

- Custos de hospedagem, domínio e e-mail mantidos em até R\$ 62,36 por mês durante o projeto, sem custo de licenças de software.

### 3.14 GOVERNANÇA E AUTORIDADE

**Patrocinador:** Aprovar o projeto, liberar o acesso à operação e aos documentos, autorizar o teste piloto e as mudanças relevantes de escopo.

**Gerente do Projeto:** Coordenar cronograma, riscos, entregas e a comunicação com os envolvidos.

**Product Owner / Responsável pelo Produto:** Priorizar funcionalidades e representar as necessidades da operação; papel exercido pela administração da empresa parceira em conjunto com a gerente do projeto.

**Equipe de Desenvolvimento:** Projetar, desenvolver, testar e documentar a solução.

**Orientação acadêmica:** Acompanhar o desenvolvimento e avaliar a aderência do trabalho aos requisitos do curso.

**Aprovação de mudanças de escopo:** Alterações relevantes deverão ser avaliadas pela gerente do projeto e aprovadas pelo patrocinador, com registro em nova versão deste documento.

### 3.15 APROVAÇÃO DO PROJETO

A aprovação deste documento representa a autorização formal para o início do projeto, considerando os objetivos, escopo, entregas, premissas, restrições, riscos e demais condições apresentadas neste documento.

**Patrocinador:** Inácio Brito (Mile Hub)

Assinatura: \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_

**Gerente do Projeto:** Marillia Braz Neves Brito

Assinatura: \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_

**Data:** \_\_\_\_ / \_\_\_\_ / \_\_\_\_\_\_

## 4 EAP

![EAP: Estrutura Analítica do Projeto Milebag](imagens/eap.png)

**1. Milebag: Gestão de Última Milha de Bagagens**

- **1.1 Gerenciamento do Projeto**

  - 1.1.1 Termo de abertura (TAP)

  - 1.1.2 EAP e cronograma

  - 1.1.3 Acompanhamento e controle

- **1.2 Levantamento de Requisitos**

  - 1.2.1 Entrevistas e observação da operação

  - 1.2.2 Análise de BDOs reais

  - 1.2.3 Requisitos funcionais

  - 1.2.4 Requisitos não funcionais

- **1.3 Projeto do Sistema**

  - 1.3.1 Diagramas de classe

  - 1.3.2 Modelo de dados multi-tenant

  - 1.3.3 Arquitetura e ambiente em contêineres

  - 1.3.4 Protótipos de telas

- **1.4 Desenvolvimento**

  - 1.4.1 Núcleo multi-tenant e segurança

  - 1.4.2 Captura do BDO com OCR

  - 1.4.3 Rotas, quilometragem e pedágios

  - 1.4.4 Aplicação do motorista (PWA offline)

  - 1.4.5 Comprovante de entrega (POD)

  - 1.4.6 Tarifas e fechamento quinzenal

- **1.5 Testes e Validação**

  - 1.5.1 Testes automatizados

  - 1.5.2 Isolamento entre tenants

  - 1.5.3 Teste piloto em operação real

  - 1.5.4 Correção de erros

- **1.6 Entrega**

  - 1.6.1 Implantação no servidor da empresa

  - 1.6.2 Documentação final

  - 1.6.3 Apresentação do projeto

## 5 ESPECIFICAÇÃO DE REQUISITOS

Lista os requisitos funcionais e não funcionais do sistema, seguidos das histórias de usuário (HU) já formuladas a partir deles.

### 5.1 Requisitos funcionais (RF)

| ID   | Requisito                                                                  | Descrição                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
|------|----------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| RF01 | Capturar imagem do BDO (via de contingência) · substituído na v1.1 (CR-08) | Registrar o BDO por fotografia, com extração automática dos campos do padrão WorldTracer por OCR (Tesseract) e tela de conferência obrigatória, na qual o reconhecimento sugere os valores e o operador confirma. A imagem original fica anexada ao registro como prova documental. Via de contingência, usada quando RF21 falhar ou atrasar.                                                                                                                                                                                                                          |
| RF02 | Autoatribuir a entrega                                                     | Permitir que o motorista atribua a si mesmo qualquer BDO disponível no sistema (recebido por e-mail, RF21, incluído pela empresa no painel ou encaminhado pela companhia aérea, RF30, e ainda sem motorista responsável).                                                                                                                                                                                                                                                                                                                                              |
| RF03 | Calcular a rota da entrega                                                 | Calcular distância, tempo estimado e trechos com pedágio por serviço de rotas de código aberto (Valhalla ou OSRM) sobre dados do OpenStreetMap, permitindo escolher entre rotas alternativas ou traçar rota própria.                                                                                                                                                                                                                                                                                                                                                   |
| RF04 | Registrar o trajeto real da viagem                                         | O sistema deve permitir que o motorista recalcule a rota quantas vezes forem necessárias durante a execução da viagem, sem bloqueio prévio. Cada cálculo de rota utilizado fica registrado com data e hora e, junto aos marcos de progresso e às coordenadas do comprovante final ou ocorrência, forma uma sequência de checkpoints que reconstrói o trajeto realmente percorrido. O valor de quilometragem, pedágio e tempo usado como base do pagamento é sempre calculado a partir dessa sequência registrada, nunca de um valor único travado no início da viagem. |
| RF05 | Vincular bagagem carona                                                    | Permitir vincular bagagens adicionais a uma entrega principal, remunerando apenas a quilometragem complementar.                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| RF06 | Registrar o comprovante de entrega (POD)                                   | Registrar foto do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas; o ciclo da entrega só se encerra mediante esse registro.                                                                                                                                                                                                                                                                                                                                                                                                       |
| RF07 | Registrar ocorrências de entrega                                           | Permitir registrar ocorrências padronizadas quando a entrega não se concretizar, reabrindo o BDO correspondente.                                                                                                                                                                                                                                                                                                                                                                                                                                                       |
| RF08 | Configurar tabelas de tarifa                                               | Permitir configurar tarifas por tenant, por motorista e por região, incluindo valores fixos e por quilômetro.                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
| RF09 | Gerar o fechamento quinzenal                                               | Emitir relatórios periódicos de pagamento de entregas e de reembolso de pedágios, separadamente e sem ajuste manual.                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| RF10 | Gerenciar empresas assinantes                                              | Permitir o cadastro de empresas assinantes (tenants), planos de assinatura e usuários, com convite ao primeiro administrador do tenant.                                                                                                                                                                                                                                                                                                                                                                                                                                |
| RF11 | Cadastrar praças de pedágio                                                | Permitir o cadastro das praças de pedágio e de seus valores por tenant, aplicados em ida e volta, com registro da data de vigência.                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| RF12 | Cadastrar e gerenciar planos de assinatura                                 | Permitir cadastrar planos diferenciados por número de motoristas ativos e volume mensal de BDOs, associando cada tenant a um plano.                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| RF13 | Parametrizar configurações por tenant                                      | Permitir que cada tenant configure, de forma independente, tabelas de tarifa, motivos de ocorrência, campos obrigatórios do formulário de baixa, bases aeroportuárias, companhias aéreas atendidas, periodicidade do fechamento e identidade visual dos relatórios.                                                                                                                                                                                                                                                                                                    |
| RF14 | Sincronizar dados capturados offline                                       | Sincronizar automaticamente, ao restabelecer a conectividade, os dados capturados offline pela aplicação do motorista (BDOs, rotas, comprovantes e ocorrências).                                                                                                                                                                                                                                                                                                                                                                                                       |
| RF15 | Emitir relatórios com identidade visual por tenant                         | Gerar os relatórios do fechamento periódico (PDF) com a identidade visual configurada por cada tenant.                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| RF16 | Emitir relatório de conferência quinzenal do motorista                     | Permitir que o motorista visualize, imprima e corrija (com justificativa obrigatória) os dados usados no cálculo do seu pagamento em cada entrega do período.                                                                                                                                                                                                                                                                                                                                                                                                          |
| RF17 | Trocar mensagens com o passageiro                                          | Permitir que o motorista troque mensagens com o passageiro vinculadas a uma entrega, por Telegram e/ou e-mail, com avisos automáticos de status (viagem iniciada, a caminho, chegada, entrega registrada). O passageiro responde sem conta no sistema.                                                                                                                                                                                                                                                                                                                 |
| RF18 | Visualizar o painel de entregas do dia                                     | Exibir ao motorista os BDOs disponíveis para autoatribuição e as suas entregas em aberto, com contador de pendentes, sem definir nem otimizar a ordem das entregas.                                                                                                                                                                                                                                                                                                                                                                                                    |
| RF19 | Registrar marcos de progresso da entrega                                   | Permitir registrar os marcos opcionais “a caminho do endereço” e “chegada no endereço”, cada um com aviso automático ao passageiro, sem bloquear o comprovante ou a ocorrência.                                                                                                                                                                                                                                                                                                                                                                                        |
| RF20 | Ligar diretamente para o passageiro                                        | Iniciar, a partir da tela da entrega, uma ligação telefônica para o telefone do passageiro capturado no BDO.                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| RF21 | Receber o BDO automaticamente por e-mail                                   | Monitorar uma caixa de entrada própria de cada tenant, extrair os campos do BDO a partir do telex do WorldTracer recebido e registrar a entrega automaticamente, sem exigir fotografia nem conferência prévia. Via principal de entrada do BDO; RF01 é a contingência.                                                                                                                                                                                                                                                                                                 |
| RF22 | Reagendar a entrega com o passageiro                                       | Na ocorrência de reagendamento, exigir a janela de data e horário combinada; a entrega é reaberta com a janela visível aos motoristas, e o passageiro é avisado.                                                                                                                                                                                                                                                                                                                                                                                                       |
| RF23 | Acionar alerta de emergência do motorista                                  | Permitir que o motorista acione, de qualquer tela, um alerta com posição, data e hora, que avisa na hora os administradores do tenant; a mesma tela oferece a ligação para o 190.                                                                                                                                                                                                                                                                                                                                                                                      |
| RF24 | Enviar o link “Acompanhe sua bagagem”                                      | Ao iniciar a viagem, enviar ao passageiro e aos administradores um link, sem login, com a posição do motorista, o destino e a etapa da entrega; encerrada a tentativa, a página mostra só o resultado.                                                                                                                                                                                                                                                                                                                                                                 |
| RF25 | Avisar os motoristas de BDO novo                                           | Avisar todos os motoristas ativos do tenant, com som, vibração e notificação do aparelho, quando um BDO novo chega por e-mail.                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| RF26 | Cadastrar companhias aéreas e seus funcionários                            | Permitir que o administrador da plataforma cadastre as companhias aéreas (código IATA único) e convide o primeiro administrador de cada uma, que cadastra os funcionários da própria companhia.                                                                                                                                                                                                                                                                                                                                                                        |
| RF27 | Registrar bagagem encontrada pela foto da etiqueta                         | Ler a etiqueta da bagagem pelo código de barras (ZXing) ou pelo texto impresso (Tesseract), com a localização da foto ou do aparelho e a sugestão do aeroporto mais próximo; o registro vale depois da conferência.                                                                                                                                                                                                                                                                                                                                                    |
| RF28 | Registrar bagagem encontrada sem etiqueta                                  | Registrar a bagagem pela foto, com a cor sugerida e descrição guiada (tipo, tamanho, cor e sinais particulares), gerando o código de bagagem sem identificação (SID) com QR code para etiqueta.                                                                                                                                                                                                                                                                                                                                                                        |
| RF29 | Consultar bagagens encontradas                                             | Consultar as bagagens da companhia com filtros, emitir a ficha em PDF, exportar a busca em CSV e procurar um número de etiqueta em todas as companhias (busca nacional).                                                                                                                                                                                                                                                                                                                                                                                               |
| RF30 | Encaminhar a bagagem encontrada para entrega                               | Encaminhar a bagagem registrada a uma empresa de entrega parceira, que recebe um BDO já confirmado; a companhia acompanha a etapa da entrega e pode cancelar enquanto nenhum motorista assumir.                                                                                                                                                                                                                                                                                                                                                                        |
| RF31 | Página institucional e pedido de demonstração                              | Apresentar o Milebag a empresas de entrega e companhias aéreas que ainda não são clientes e receber pedidos de demonstração pelo formulário, enviado por e-mail, e pelo WhatsApp.                                                                                                                                                                                                                                                                                                                                                                                      |
| RF32 | Corrigir os dados do passageiro de um BDO                                  | Permitir que o administrador da empresa corrija o nome, o endereço, o telefone e o e-mail do passageiro até a conclusão da entrega, com motivo obrigatório e histórico de cada alteração.                                                                                                                                                                                                                                                                                                                                                                              |

### 5.2 Requisitos não funcionais (RNF)

| ID    | Requisito                                                               | Descrição                                                                                                                                                                                                |
|-------|-------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| RNF01 | Isolar os dados entre tenants                                           | Os dados de um tenant não podem ser acessíveis a outro; isolamento imposto em nível de linha no banco de dados (Row Level Security), verificado por testes automatizados de vazamento a cada incremento. |
| RNF02 | Operar sem conexão                                                      | A aplicação do motorista deve operar offline, armazenando dados localmente e sincronizando automaticamente quando a rede for restabelecida.                                                              |
| RNF03 | Proteger o acesso e os dados pessoais                                   | Autenticação por token (JWT com claim de tenant), autorização por perfil e tratamento dos dados pessoais do passageiro em conformidade com a LGPD.                                                       |
| RNF04 | Ser utilizável em campo pelo motorista                                  | Interface utilizável em smartphone, durante a rota, com o mínimo de toques possível por entrega.                                                                                                         |
| RNF05 | Documentar a interface de programação                                   | API documentada em padrão OpenAPI, gerada a partir do código (Springdoc).                                                                                                                                |
| RNF06 | Manter acurácia mínima de extração do OCR · substituído na v1.1 (CR-08) | Extração automática dos campos do BDO com acerto mínimo de 90% em amostra de documentos reais, mitigado por pré-tratamento de imagem e treino do Tesseract.                                              |
| RNF07 | Ser implantável de forma reproduzível                                   | Aplicação implantada em contêineres (Docker/Podman), com ambiente padronizado e reprodutível em qualquer máquina.                                                                                        |
| RNF08 | Operar sem custo de licenciamento                                       | Pilha tecnológica composta exclusivamente por software livre e de código aberto, sem serviços pagos ou licenças comerciais.                                                                              |
| RNF09 | Exibir atribuição dos dados do OpenStreetMap                            | Telas com mapas construídos a partir do OpenStreetMap devem exibir atribuição visível, conforme exigido pela licença ODbL.                                                                               |
| RNF10 | Provisionar novos tenants sem implantação dedicada                      | O provisionamento de uma nova empresa assinante não exige infraestrutura própria, apenas criação do registro do tenant e convite ao primeiro administrador.                                              |
| RNF11 | Manter a aplicação do motorista estável e econômica em bateria          | Suportar uma jornada inteira sem travar, fechar sozinha ou esgotar a bateria: tela de recuperação em vez de tela branca, nada rodando em segundo plano, GPS e câmera só no momento do registro.          |

### 5.3 Histórias de usuário (HU)

Cada HU segue o formato **Como** \<persona\>, **eu quero** \<ação\>, **para que** \<benefício\>, seguido do(s) requisito(s) relacionado(s) e dos critérios de aceite.

**Índice**

| HU   | Título                                                                            | Persona                                                        | Requisito(s)                 |
|------|-----------------------------------------------------------------------------------|----------------------------------------------------------------|------------------------------|
| HU01 | Capturar o BDO por fotografia (via de contingência) · substituída na v1.1 (CR-08) | Motorista                                                      | RF01                         |
| HU02 | Autoatribuir a entrega                                                            | Motorista                                                      | RF02, RF21                   |
| HU03 | Calcular e recalcular a rota da entrega                                           | Motorista                                                      | RF03                         |
| HU04 | Iniciar a viagem e registrar o trajeto real                                       | Motorista                                                      | RF04                         |
| HU05 | Vincular bagagem carona à entrega                                                 | Motorista                                                      | RF05                         |
| HU06 | Registrar o comprovante de entrega                                                | Motorista                                                      | RF06                         |
| HU07 | Registrar ocorrência de não entrega                                               | Motorista                                                      | RF07                         |
| HU08 | Operar offline e sincronizar automaticamente                                      | Motorista                                                      | RF14, RNF02                  |
| HU17 | Conferir e corrigir meu relatório quinzenal                                       | Motorista                                                      | RF16, RN13                   |
| HU18 | Trocar mensagens com o passageiro                                                 | Motorista                                                      | RF17, RD02, RD14, RI12       |
| HU19 | Visualizar o painel de entregas do dia                                            | Motorista                                                      | RF18, RD15, RI13, RF21       |
| HU20 | Registrar marcos de progresso da entrega em campo                                 | Motorista                                                      | RF19, RD05, RI14             |
| HU21 | Ligar diretamente para o passageiro                                               | Motorista                                                      | RF20, RD02, RI15             |
| HU28 | Ver quando o BDO está com endereço ou telefone incompleto                         | Motorista                                                      | RN15, RI16                   |
| HU29 | Reagendar a entrega com o passageiro                                              | Motorista                                                      | RF22, RD07, RI17             |
| HU30 | Acionar alerta de emergência                                                      | Motorista / Administrador do tenant                            | RF23, RD16, RI18             |
| HU31 | Acompanhar a bagagem em tempo real                                                | Passageiro / Motorista / Administrador do tenant               | RF24, RN16, RD17, RI19       |
| HU32 | Ser avisado com som quando chega uma bagagem nova                                 | Motorista                                                      | RF25, RD18, RI20             |
| HU09 | Configurar tabelas de tarifa                                                      | Administrador do tenant                                        | RF08                         |
| HU10 | Cadastrar praças de pedágio                                                       | Administrador do tenant                                        | RF11                         |
| HU11 | Parametrizar configurações do tenant                                              | Administrador do tenant                                        | RF13                         |
| HU12 | Gerar o fechamento quinzenal                                                      | Administrador do tenant                                        | RF09                         |
| HU13 | Emitir relatórios com identidade visual do tenant                                 | Administrador do tenant                                        | RF15                         |
| HU14 | Cadastrar empresa assinante (tenant)                                              | Administrador da plataforma                                    | RF10                         |
| HU15 | Convidar o primeiro administrador do tenant                                       | Administrador da plataforma                                    | RF10                         |
| HU16 | Gerenciar planos de assinatura                                                    | Administrador da plataforma                                    | RF12                         |
| HU33 | Cadastrar companhias aéreas e seus funcionários                                   | Administrador da plataforma / Administrador da companhia aérea | RF26, RD19                   |
| HU34 | Registrar bagagem encontrada pela foto da etiqueta                                | Funcionário da companhia aérea                                 | RF27, RD20, RI21             |
| HU35 | Registrar bagagem encontrada sem etiqueta                                         | Funcionário da companhia aérea                                 | RF28, RD20, RD21, RI22       |
| HU36 | Consultar bagagens encontradas, emitir a ficha e buscar a etiqueta no país        | Administrador / Funcionário da companhia aérea                 | RF29, RD20, RD21, RD22, RI23 |
| HU37 | Encaminhar a bagagem encontrada para entrega                                      | Administrador / Funcionário da companhia aérea                 | RF30, RD23, RI24             |
| HU38 | Conhecer o Milebag e pedir uma demonstração                                       | Visitante (empresa de entrega / companhia aérea)               | RF31, RI25                   |

#### 5.3.1 Motorista

**HU01: Capturar o BDO por fotografia (via de contingência)**

**Como** motorista, **eu quero** fotografar o BDO recebido da companhia aérea quando ele não tiver chegado automaticamente no sistema, **para que** eu não fique parado em campo esperando uma falha do recebimento automático (RF21) ser corrigida.

*Requisito(s) relacionado(s):* RF01

*Critérios de aceite:*

- Devo poder fotografar um BDO a qualquer momento, mesmo sem saber se ele já chegou automaticamente por e-mail (RF21).
- Ao fotografar o BDO, o sistema deve extrair automaticamente os campos do padrão WorldTracer por OCR.
- Antes de confirmar o registro, devo ver uma tela de conferência com os valores sugeridos pelo OCR, podendo corrigi-los (RI01, RN01): conferência exclusiva desta via; o BDO recebido automaticamente (RF21) não passa por ela.
- A imagem original do BDO deve ficar anexada ao registro como prova documental (RD02).
- O registro só é salvo após minha confirmação explícita na tela de conferência.

**Substituída em 21/11/2026 (CR-08).** A captura do BDO por fotografia foi removida do sistema. O BDO entra pelo e-mail (RF21) ou é incluído pela empresa no painel, colando o telex do WorldTracer ou digitando (API PR \#32, app PR \#46, migração V49). Os BDOs capturados antes ficam no histórico. Registro da mudança: documento de solicitações de mudança do projeto (CR-08).

**HU02: Autoatribuir a entrega**

**Como** motorista, **eu quero** atribuir a mim mesmo uma entrega a partir de um BDO disponível no sistema, seja um que acabei de fotografar ou um que já chegou automaticamente por e-mail, **para que** eu assuma a responsabilidade pela entrega sem depender de distribuição manual pelo back-office, e sem precisar fotografar um documento que a empresa já recebeu digitalmente.

*Requisito(s) relacionado(s):* RF02, RF21

*Critérios de aceite:*

- A opção de autoatribuição deve estar disponível imediatamente após a confirmação do BDO na tela de conferência, quando eu tiver acabado de fotografar um (HU01).
- Devo também poder autoatribuir a mim mesmo qualquer BDO que já esteja no sistema e ainda sem motorista responsável, inclusive um recebido automaticamente por e-mail (RF21), a partir da lista de BDOs disponíveis do painel (HU19).
- Ao autoatribuir um BDO recebido por e-mail, devo ver os mesmos dados que veria na tela de conferência de HU01, mas sem precisar confirmar ou corrigir nada: esse BDO não passa pela conferência de HU01.
- Uma vez autoatribuída, a entrega passa a constar na minha lista de entregas em andamento (HU19), e some da lista de BDOs disponíveis para outros motoristas.

**HU03: Calcular e recalcular a rota da entrega**

**Como** motorista, **eu quero** ver as rotas sugeridas até o endereço de entrega, com distância, tempo e pedágios, e poder recalcular a rota sempre que precisar durante o trajeto, **para que** eu possa escolher a rota mais adequada, traçar uma rota própria, ou me adaptar a problemas reais na estrada sem travar meu trabalho.

*Requisito(s) relacionado(s):* RF03, RD04, RN14

*Critérios de aceite:*

- O sistema deve calcular ao menos uma rota sugerida com distância, tempo estimado e trechos com pedágio.
- Devo poder escolher entre rotas alternativas sugeridas ou traçar uma rota própria (RI03).
- Devo poder repetir esse cálculo quantas vezes for necessário durante a execução da viagem, não só antes de partir; cada cálculo usado fica registrado no histórico do trajeto (RD04), sem descartar os anteriores.
- A navegação acontece dentro do próprio app; o sistema não abre um app de mapas externo para me guiar.
- Se o trajeto final divergir significativamente da rota inicialmente sugerida, devo informar uma justificativa (RN14) antes de encerrar a entrega, sem que isso me impeça de concluí-la.

**HU04: Iniciar a viagem e registrar o trajeto real**

**Como** motorista, **eu quero** iniciar a viagem e poder ajustar a rota sempre que precisar durante o trajeto, **para que** eu consiga lidar com problemas reais na estrada (trânsito, obras, desvios) sem ficar travado numa rota única, e a empresa ainda consiga conferir a quilometragem que eu realmente rodei.

*Requisito(s) relacionado(s):* RF03, RF04, RD04, RN02, RN14

*Critérios de aceite:*

- Ao iniciar a viagem, o sistema deve registrar o ponto de partida (coordenadas GPS e horário) (RD04).
- Devo poder recalcular a rota (HU03) quantas vezes forem necessárias durante a execução, sem bloqueio; cada cálculo usado fica registrado no histórico do trajeto (RD04), sem apagar os anteriores.
- Se o trajeto final divergir significativamente da rota inicialmente sugerida, devo informar uma justificativa antes de encerrar a entrega, mas nunca sou impedido de concluir por causa disso (RN14).
- O valor de quilometragem, pedágio e tempo usado no meu pagamento deve ser sempre reconstituível a partir da sequência de cálculos e checkpoints registrados durante a viagem (RN02).

**HU05: Vincular bagagem carona à entrega**

**Como** motorista, **eu quero** vincular uma bagagem adicional (carona) a uma entrega principal já em andamento, **para que** eu possa entregar mais de uma mala na mesma viagem sem abrir uma nova entrega completa.

*Requisito(s) relacionado(s):* RF05

*Critérios de aceite:*

- Devo poder capturar o BDO da bagagem carona e associá-lo a uma entrega principal já iniciada (RD03).
- A remuneração da bagagem carona deve considerar apenas a quilometragem complementar, não uma viagem completa (RN03).

**HU06: Registrar o comprovante de entrega**

**Como** motorista, **eu quero** registrar o comprovante de entrega ao concluir a devolução da bagagem, **para que** a entrega seja considerada oficialmente concluída e a empresa tenha prova para a companhia aérea.

*Requisito(s) relacionado(s):* RF06

*Critérios de aceite:*

- O registro deve incluir foto do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas (RD06).
- A entrega só muda para o estado “encerrada com sucesso” após esse registro completo (RN04, RD05).
- Sem conexão, devo poder registrar o comprovante normalmente e tê-lo sincronizado depois (ver HU08).

**HU07: Registrar ocorrência de não entrega**

**Como** motorista, **eu quero** registrar uma ocorrência padronizada quando não conseguir concluir a entrega, **para que** o BDO seja reaberto e a situação fique documentada para nova tentativa.

*Requisito(s) relacionado(s):* RF07

*Critérios de aceite:*

- Devo escolher a ocorrência a partir de um catálogo padronizado, configurável por tenant (RD07).
- Ao registrar a ocorrência, o BDO correspondente deve ser reaberto automaticamente (RN05, RD05).
- A entrega associada não pode permanecer marcada como concluída sem comprovante.

**HU08: Operar offline e sincronizar automaticamente**

**Como** motorista, **eu quero** continuar capturando BDOs, rotas, comprovantes e ocorrências mesmo sem conexão com a internet, **para que** interrupções de rede durante a rota não interrompam meu trabalho.

*Requisito(s) relacionado(s):* RF14, RNF02

*Critérios de aceite:*

- Todas as ações de captura (BDO, rota, POD, ocorrência) devem funcionar normalmente sem conexão, armazenando os dados localmente no dispositivo.
- A interface deve indicar visivelmente quando estou operando offline e quais registros estão pendentes de sincronização (RI05).
- Assim que a conectividade for restabelecida, os dados pendentes devem ser sincronizados automaticamente, sem ação manual de minha parte.

**HU17: Conferir e corrigir meu relatório quinzenal**

**Como** motorista, **eu quero** visualizar, imprimir e corrigir (com justificativa) os dados usados no cálculo do meu pagamento em cada entrega do período, **para que** eu possa conferir o valor antes do fechamento e resolver divergências sem depender de contato manual com a empresa.

*Requisito(s) relacionado(s):* RF16, RN13, RD13, RI11

*Critérios de aceite:*

- Devo poder visualizar e imprimir um relatório com todas as minhas entregas do período de fechamento em andamento, incluindo os valores usados no cálculo do pagamento de cada uma (RI11).
- Para uma entrega específica, devo poder corrigir diretamente a quilometragem, a tarifa aplicada ou o valor de pedágio usado no cálculo (RD13).
- Não devo conseguir salvar nenhuma correção sem preencher uma justificativa (RI11, RN13).
- O valor finalmente consolidado do trajeto deve continuar visível e preservado, mesmo depois de eu registrar um ajuste: a correção não apaga o dado original (RD13, RN02).
- O fechamento gerado pelo administrador do tenant deve usar o valor mais recente (meu ajuste, se eu tiver feito algum) no cálculo do pagamento (RN13).

**HU18: Trocar mensagens com o passageiro**

**Como** motorista, **eu quero** enviar e receber mensagens do passageiro por Telegram e/ou e-mail, vinculadas à entrega que estou fazendo, incluindo avisos automáticos de status, **para que** eu não precise usar meu WhatsApp ou telefone pessoal para resolver imprevistos da entrega, e o passageiro fique informado sem que eu precise ligar.

*Requisito(s) relacionado(s):* RF17, RD02, RD14, RI12

*Critérios de aceite:*

- Devo poder ver, para cada entrega, uma única conversa com o passageiro daquela entrega, sem misturar mensagens de outras entregas, mesmo quando a troca acontece em dois canais (Telegram e e-mail) (RD14).
- Devo poder enviar uma mensagem de texto ao passageiro a partir da tela da entrega, com o mínimo de toques possível; o sistema escolhe o canal automaticamente — e-mail sempre que capturado, Telegram assim que o passageiro tiver iniciado a conversa a partir do convite recebido por e-mail — sem eu precisar escolher manualmente (RI12, RD14).
- Devo receber a resposta do passageiro, mandada por ele pelo próprio Telegram ou pelo próprio e-mail, na mesma conversa, mesmo ele não tendo conta no sistema (RD14).
- O sistema deve registrar automaticamente, na mesma conversa, notificações de mudança de status da entrega (ex.: “saiu para entrega”), sem que eu precise digitá-las (RF17).
- Se a entrega não tiver e-mail do passageiro capturado no BDO, devo ver esse aviso claramente, sem uma conversa “vazia” que pareça um erro — sem e-mail não há como convidar o passageiro ao Telegram (RD02).
- O passageiro deve conseguir acessar e responder a essa conversa pelo próprio aplicativo de Telegram (gratuito, após tocar uma vez no link de convite recebido por e-mail) ou cliente de e-mail que já usa, sem login nem cadastro no sistema do Milebag (RI12, RD14).

**HU19: Visualizar o painel de entregas do dia**

**Como** motorista, **eu quero** ver os BDOs disponíveis para eu atribuir a mim mesmo e todas as minhas entregas do dia ainda pendentes, numa única tela, com um contador de quantas restam, **para que** eu saiba o que já posso pegar para entregar e quanto trabalho falta, sem precisar fotografar um BDO que a empresa já recebeu digitalmente.

*Requisito(s) relacionado(s):* RF18, RD15, RI13, RF21

*Critérios de aceite:*

- Devo ver, numa lista, os BDOs recebidos pelo sistema (por e-mail, RF21, ou por fotografia de outro motorista que não chegou a autoatribuir) que ainda não têm motorista responsável, e poder autoatribuir qualquer um deles a mim com um toque (HU02).
- Devo ver, numa segunda lista, todas as entregas autoatribuídas a mim (HU02) que ainda não foram encerradas com comprovante (HU06) ou ocorrência (HU07), incluindo bagagens carona vinculadas (HU05).
- Um contador visível deve mostrar quantas entregas da segunda lista restam pendentes, decrementando a cada baixa registrada.
- A partir de qualquer uma das duas listas, devo poder abrir o detalhe do BDO/entrega (passageiro, endereço, dados do BDO, bagagens vinculadas).
- Ao autoatribuir um BDO da primeira lista, ele deve sumir dela e a entrega correspondente deve aparecer na segunda.
- Ao concluir a baixa de uma entrega, devo retornar automaticamente a esta tela, já atualizada.
- A ordem de exibição em ambas as listas é a de chegada/captura do BDO; o sistema não define nem otimiza automaticamente nenhuma sequência (RN12 permanece intacta: isso não é roteirização automática de múltiplas paradas).

**HU20: Registrar marcos de progresso da entrega em campo**

**Como** motorista, **eu quero** registrar que estou a caminho do endereço e que cheguei ao local, **para que** o passageiro seja avisado automaticamente do andamento da entrega, sem que eu precise fazer isso por outro canal.

*Requisito(s) relacionado(s):* RF19, RD05, RI14

*Critérios de aceite:*

- Durante a execução de uma entrega, devo poder registrar os marcos “a caminho do endereço” e “chegada no endereço”, cada um com uma ação de um toque (RI02, RI14).
- Registrar esses marcos não pode ser pré-condição para registrar o comprovante de entrega (HU06) ou uma ocorrência (HU07); devo poder pular direto para o desfecho a qualquer momento.
- Cada marco registrado deve disparar automaticamente uma notificação ao passageiro na mesma conversa da entrega (HU18, RF17), quando houver contato disponível (RD02).
- O marco mais recente de cada entrega deve ficar visível no painel de entregas do dia (HU19).

**HU21: Ligar diretamente para o passageiro**

**Como** motorista, **eu quero** ligar diretamente para o passageiro a partir da tela da entrega, **para que** eu resolva rapidamente uma dúvida ou imprevisto sem precisar sair do app para buscar o número em outro lugar.

*Requisito(s) relacionado(s):* RF20, RD02, RI15

*Critérios de aceite:*

- Na tela da entrega, devo ver uma opção de ligação direta para o passageiro, usando o telefone capturado no BDO (RD02).
- Ao acionar essa opção, o sistema deve iniciar a chamada telefônica pelo próprio dispositivo (ex.: link tel:), sem exigir que eu digite ou copie o número manualmente.
- Essa opção deve estar disponível no mesmo local onde vejo a conversa por mensagens da entrega (HU18).

**HU28: Ver quando o BDO está com endereço ou telefone incompleto**

**Como** motorista, **eu quero** ser avisado, antes de assumir ou sair para uma entrega, de que o BDO está com o endereço sem número ou o telefone do passageiro ausente ou inválido, **para que** eu confirme esses dados antes de pegar a estrada, em vez de descobrir a falta só na porta do passageiro.

*Requisito(s) relacionado(s):* RN15, RI16, RD02, RI01, RD15

*Critérios de aceite:*

- Na conferência do BDO capturado por fotografia (HU01), devo ver um aviso dizendo o que está incompleto (ex.: “Endereço sem número”, “Telefone com número de dígitos inválido”), atualizado enquanto corrijo os campos.
- O aviso não me impede de confirmar o BDO (RN15).
- Na lista de BDOs disponíveis (HU19) e no detalhe da entrega, um BDO incompleto mostra o mesmo aviso — inclusive os BDOs recebidos por e-mail (RF21), que não passam pela conferência.
- O aviso não me impede de assumir nem de entregar.
- Um endereço com “S/N” conta como número informado.

**HU29: Reagendar a entrega com o passageiro**

**Como** motorista, **eu quero** registrar que combinei com o passageiro uma nova data e faixa de horário para a entrega, **para que** a próxima tentativa — minha ou de outro motorista — aconteça no horário combinado, e o passageiro receba a confirmação.

*Requisito(s) relacionado(s):* RF22, RF07, RD07, RN05, RI17, RF17, RD15

*Critérios de aceite:*

- Ao registrar uma ocorrência (HU07) com um motivo do tipo reagendamento, devo informar a data e os horários de início e de fim combinados; sem eles, o registro não é aceito.
- O fim deve ser posterior ao início e ainda não ter passado.
- Motivos que não são de reagendamento não pedem janela.
- A entrega é reaberta (RN05) e volta à lista de disponíveis (HU19), mostrando a janela combinada a qualquer motorista; quem a assumir continua vendo a janela no painel e no detalhe.
- O passageiro recebe automaticamente uma mensagem com a nova data e faixa de horário (HU18), quando houver contato.
- O registro funciona offline e é sincronizado depois (HU08).
- O administrador do tenant define quais motivos do catálogo são de reagendamento (HU11).
- As listas continuam na ordem de chegada do BDO: a janela não reordena nada (RN12).

**HU30: Acionar alerta de emergência**

**Como** motorista, **eu quero** acionar um alerta de emergência de qualquer tela do aplicativo, com a minha localização, **para que** a empresa saiba na hora que eu preciso de ajuda e onde estou.

*Requisito(s) relacionado(s):* RF23, RD16, RI18, RNF03

*Critérios de aceite:*

- Em qualquer tela do aplicativo do motorista, devo chegar ao envio do alerta com no máximo dois toques (abrir → confirmar).
- A mesma tela oferece a ligação direta para o 190.
- O alerta registra minha posição quando o GPS responde, mas é enviado mesmo sem posição.
- Também registra data e hora e a entrega em andamento, se houver.
- Os administradores da empresa recebem um e-mail imediato com meu nome, a hora e um link para a posição no mapa.
- Sem conexão, a tela me diz que o alerta não pode ser enviado e destaca a ligação para o 190.
- Depois de enviado, vejo a confirmação com o horário e posso cancelar o alerta se acionei por engano.
- Acionar de novo com um alerta em aberto não cria um segundo alerta.
- Como administrador do tenant, vejo em destaque, em todas as telas do back-office, os alertas em aberto, e posso marcá-los como atendidos com uma observação. O histórico de alertas fica disponível e nunca é apagado.
- Um motorista não vê alertas de outros motoristas; um tenant não vê alertas de outro tenant (RNF01).

**HU31: Acompanhar a bagagem em tempo real**

**Como** passageiro que vai receber a bagagem, **eu quero** receber um link “Acompanhe sua bagagem” assim que o motorista sair para a minha entrega, **para que** eu veja onde o motorista está e me organize para recebê-lo, sem precisar ligar perguntando.

*Requisito(s) relacionado(s):* RF24, RN16, RD17, RI19, RF17, RNF03, RNF11

*Critérios de aceite:*

- Ao iniciar a viagem, o passageiro recebe o link junto do aviso “O motorista iniciou o trajeto…”, por e-mail e, se já tiver vinculado a conversa no Telegram, também pelo Telegram.
- Os administradores da empresa recebem o mesmo link por e-mail.
- Sem e-mail do passageiro no BDO, o link não é enviado ao passageiro (não há canal), mas continua indo aos administradores.
- O link abre sem login, no celular, e mostra a empresa, o número do BDO, a etapa da entrega, o mapa com a posição do motorista e o destino, e a hora da última atualização.
- A página se atualiza sozinha enquanto a viagem estiver em andamento.
- Enquanto há viagem em andamento e o aplicativo do motorista está aberto, a posição dele é enviada a cada 15 segundos, de qualquer tela do aplicativo.
- Com o aplicativo minimizado, a tela apagada ou sem sinal, a página avisa há quanto tempo a posição não é atualizada.
- Depois do comprovante, a página mostra “Entregue”; depois de uma ocorrência, “Não foi possível entregar nesta tentativa” (com a nova janela, se reagendada). Em nenhum dos dois casos mostra mais a posição.
- Só a última posição é guardada; o percurso não fica registrado para quem tem o link.
- Link inexistente mostra “Link de acompanhamento inválido”.
- Uma nova tentativa de entrega gera um link novo; o anterior mostra o resultado da tentativa dele.
- A página nunca mostra o telefone, o e-mail ou o nome completo do motorista.
- Um link não dá acesso a nenhum outro dado do tenant (RNF01).

**HU32: Ser avisado com som quando chega uma bagagem nova**

**Como** motorista, **eu quero** ouvir um aviso sonoro sempre que um BDO novo chegar por e-mail, **para que** eu saiba na hora que há uma bagagem pronta para retirar no aeroporto, sem precisar ficar conferindo o painel.

*Requisito(s) relacionado(s):* RF25, RD18, RI20, RF21, RF02, RNF11

*Critérios de aceite:*

- Quando um BDO novo chega pelo e-mail da empresa, todos os motoristas ativos da empresa são avisados; motoristas de outras empresas, nunca (RNF01).
- Com o aplicativo aberto, em qualquer tela: toca um sinal sonoro curto, o aparelho vibra (quando permite) e aparece “Nova bagagem para retirar no aeroporto”, com o número do BDO e o atalho “Ver” para o painel.
- Com o aplicativo fechado: chega uma notificação do sistema com o som do aparelho; ao tocá-la, o aplicativo abre no painel.
- A notificação com o aplicativo fechado só vale para quem a ativou na Conta; a Conta mostra se está ativada, desativada, bloqueada no navegador ou indisponível no aparelho.
- Sair da conta desativa as notificações daquele aparelho.
- BDO capturado por fotografia e entrega reaberta não disparam o aviso.
- Um mesmo BDO não avisa duas vezes no mesmo aparelho.
- Sem conexão, o aviso aparece quando a conexão voltar, se o BDO ainda estiver disponível.

#### 5.3.2 Administrador do tenant

**HU09: Configurar tabelas de tarifa**

**Como** administrador do tenant, **eu quero** configurar as tarifas pagas por entrega, **para que** o valor pago a cada motorista reflita os acordos comerciais da minha empresa.

*Requisito(s) relacionado(s):* RF08

*Critérios de aceite:*

- Devo poder cadastrar valores fixos e valores por quilômetro (RD09).
- Devo poder definir tarifas específicas por motorista e por região, além de uma tarifa padrão do tenant (RN07).
- As tarifas configuradas devem ser usadas no cálculo do fechamento periódico (HU12), sem afetar tenants diferentes do meu (RNF01).

**HU10: Cadastrar praças de pedágio**

**Como** administrador do tenant, **eu quero** cadastrar as praças de pedágio e seus valores, **para que** o reembolso de pedágio pago aos motoristas seja calculado corretamente.

*Requisito(s) relacionado(s):* RF11

*Critérios de aceite:*

- Devo poder cadastrar uma praça de pedágio com valor e data de vigência (RD08).
- O cálculo de reembolso deve sempre considerar o trajeto de ida e de volta (RN06).
- Ao atualizar o valor de uma praça, o valor anterior deve ser preservado com sua data de vigência, para não alterar viagens já encerradas e com trajeto consolidado (RN02).

**HU11: Parametrizar configurações do tenant**

**Como** administrador do tenant, **eu quero** configurar os motivos de ocorrência, os campos obrigatórios do formulário de baixa, as bases aeroportuárias, as companhias aéreas atendidas e a periodicidade do fechamento, **para que** o sistema se adapte à forma como minha empresa opera, sem depender do fornecedor do sistema.

*Requisito(s) relacionado(s):* RF13

*Critérios de aceite:*

- Cada uma dessas configurações deve ser exclusiva do meu tenant, sem afetar ou ser afetada por outros tenants (RNF01).
- O catálogo de ocorrências configurado aqui deve ser o mesmo exibido ao motorista ao registrar uma ocorrência (RD07, HU07).
- Os campos obrigatórios configurados devem refletir-se na interface de baixa exibida ao motorista (RI10).

**HU12: Gerar o fechamento quinzenal**

**Como** administrador do tenant, **eu quero** gerar o fechamento periódico de pagamento de entregas e de reembolso de pedágios, **para que** eu saiba exatamente quanto devo pagar a cada motorista, sem apuração manual.

*Requisito(s) relacionado(s):* RF09

*Critérios de aceite:*

- O fechamento deve considerar os trajetos consolidados das viagens (HU04) e as tarifas vigentes no período (HU09, RD10).
- O relatório de pagamento de entregas e o de reembolso de pedágios devem ser gerados separadamente (RN08).
- O fechamento deve ser gerado sem exigir ajuste manual de valores.

**HU13: Emitir relatórios com identidade visual do tenant**

**Como** administrador do tenant, **eu quero** que os relatórios do fechamento sejam emitidos com o logotipo e a identidade visual da minha empresa, **para que** eu possa enviá-los diretamente à companhia aérea contratante sem retrabalho de formatação.

*Requisito(s) relacionado(s):* RF15

*Critérios de aceite:*

- Devo poder configurar a identidade visual (logotipo/cabeçalho) do meu tenant (RI07).
- Todo relatório de fechamento gerado (HU12) deve aplicar essa identidade visual automaticamente.

#### 5.3.3 Administrador da plataforma

**HU14: Cadastrar empresa assinante (tenant)**

**Como** administrador da plataforma, **eu quero** cadastrar uma nova empresa de entrega como tenant, **para que** ela possa começar a operar no sistema sem que eu precise implantar uma instância dedicada para ela.

*Requisito(s) relacionado(s):* RF10

*Critérios de aceite:*

- O cadastro deve criar o registro do tenant, associado a um plano de assinatura (HU16, RD11).
- Nenhuma etapa de instalação ou configuração de infraestrutura deve ser necessária para o novo tenant (RN09, RNF10).
- Os dados do novo tenant devem ficar isolados de todos os demais tenants desde o primeiro registro (RNF01).

**HU15: Convidar o primeiro administrador do tenant**

**Como** administrador da plataforma, **eu quero** que, ao concluir o cadastro de um tenant, o primeiro administrador dele receba um convite para acessar o sistema, **para que** a empresa assinante comece a operar em poucas horas, sem intervenção manual adicional.

*Requisito(s) relacionado(s):* RF10

*Critérios de aceite:*

- O convite deve ser disparado automaticamente ao final do cadastro do tenant (HU14, RI09).
- O convite deve permitir que o destinatário defina suas credenciais de acesso e assuma o papel de administrador daquele tenant (RD12).

**HU16: Gerenciar planos de assinatura**

**Como** administrador da plataforma, **eu quero** cadastrar e associar planos de assinatura aos tenants, diferenciados por número de motoristas ativos e volume mensal de BDOs, **para que** a comercialização do serviço reflita o porte e o uso de cada empresa assinante.

*Requisito(s) relacionado(s):* RF12

*Critérios de aceite:*

- Devo poder cadastrar planos com limites de motoristas ativos e de volume mensal de BDOs (RD11).
- Cada tenant deve estar associado a exatamente um plano vigente (RD11, RN10).
- Devo poder alterar o plano de um tenant já existente, sem necessidade de reimplantação.

**HU33: Cadastrar companhias aéreas e seus funcionários**

**Como** administrador da plataforma, **eu quero** cadastrar as companhias aéreas e dar a cada uma um administrador que cadastre os próprios funcionários, **para que** os funcionários das companhias possam registrar no Milebag as bagagens encontradas nos aeroportos, em vez de trocar fotos em grupos de WhatsApp.

*Requisito(s) relacionado(s):* RF26, RD19, RF10, RNF01

*Critérios de aceite:*

- Na plataforma, cadastro a companhia com nome, identificador de acesso e código IATA de duas letras; o código não pode repetir o de outra companhia.
- O primeiro administrador recebe o convite por e-mail, como nas empresas assinantes, e ao ativá-lo entra como administrador da companhia.
- A plataforma lista as companhias cadastradas com o código IATA.
- O administrador da companhia cadastra funcionários um a um ou em lote, altera nome e login, ativa e desativa e redefine a senha, com as mesmas regras do cadastro de motoristas.
- Funcionário desativado não entra mais e tem as sessões encerradas.
- Uma companhia não vê os funcionários de outra, nem os dados das empresas de entrega, e vice-versa (RNF01).
- Os perfis da companhia não acessam as funções das empresas de entrega (entregas, tarifas, motoristas etc.).
- O funcionário entra e cai na área da companhia; o registro de bagagens chega nas próximas HUs.

#### 5.3.4 Companhia aérea

**HU34: Registrar bagagem encontrada pela foto da etiqueta**

**Como** funcionário da companhia aérea, **eu quero** fotografar a etiqueta de uma bagagem encontrada e ter os dados e o local registrados automaticamente, **para que** a bagagem fique localizável no cadastro da companhia, sem depender de fotos trocadas em grupos de WhatsApp.

*Requisito(s) relacionado(s):* RF27, RD20, RI21, RF26, RNF08

*Critérios de aceite:*

- Pelo celular, fotografo a etiqueta; o sistema lê o código de barras e, se não der, o texto impresso.
- Vejo para conferir: número da etiqueta, companhia, aeroporto de destino, voo e nome do passageiro — os que foram lidos já preenchidos, os outros em branco.
- A localização vem da própria foto, se ela tiver GPS, ou do celular; a tela diz de onde veio.
- O sistema sugere o aeroporto brasileiro mais próximo, com a distância; posso escolher outro, e sem localização escolho na lista.
- Só registro com número da etiqueta e aeroporto preenchidos.
- Posso descartar uma leitura que não quero registrar; depois de registrada, a bagagem não é apagada.
- No meu início vejo os registros recentes da minha companhia e os meus rascunhos por conferir.
- Outra companhia não vê os registros da minha (RNF01).

**HU35: Registrar bagagem encontrada sem etiqueta**

**Como** funcionário da companhia aérea, **eu quero** fotografar uma bagagem encontrada sem etiqueta, descrevê-la com poucos toques e colar nela um código do Milebag, **para que** ela possa ser reconhecida pelo passageiro e localizada no cadastro, mesmo sem nenhum dado do dono, em vez de virar uma foto enviada a um grupo de WhatsApp.

*Requisito(s) relacionado(s):* RF28, RD20, RD21, RI22, RF26, RNF08

*Critérios de aceite:*

- Pelo celular, fotografo a bagagem; o sistema sugere a cor predominante tirada da foto, que posso trocar.
- Descrevo a bagagem com opções de toque: tipo (mala rígida, mala de tecido, mochila, bolsa, caixa, instrumento musical, carrinho de bebê ou outro), tamanho (P, M ou G), cor e sinais particulares (fitas, adesivos, cadeado, avarias); marca e observações são opcionais.
- A localização e o aeroporto funcionam como no registro com etiqueta (HU34): da foto ou do celular, com o aeroporto mais próximo sugerido.
- Só registro com tipo, tamanho, cor e aeroporto preenchidos.
- Ao registrar, o sistema gera o código de bagagem sem identificação (ex.: SID-GRU-2026-000123), único no país, com QR code, numa etiqueta pronta para imprimir e colar na bagagem.
- Posso descartar a foto antes de registrar; depois de registrada, a bagagem não é apagada.
- No meu início, os registros recentes mostram o código SID, o tipo e a cor das bagagens sem etiqueta; posso reabrir a etiqueta para imprimir de novo.
- Outra companhia não vê os registros da minha (RNF01).

**HU36: Consultar bagagens encontradas, emitir a ficha e buscar a etiqueta no país**

**Como** administrador ou funcionário da companhia aérea, **eu quero** consultar as bagagens encontradas pela minha companhia, emitir a ficha de cada uma, exportar a busca e procurar uma etiqueta em todo o país, **para que** eu ache rápido a bagagem que um passageiro procura, documente o achado e saiba se outra companhia já encontrou aquela bagagem.

*Requisito(s) relacionado(s):* RF29, RD20, RD21, RD22, RI23, RF26, RNF01

*Critérios de aceite:*

- Vejo a lista das bagagens encontradas pela minha companhia, das mais recentes para as mais antigas, e filtro por aeroporto, período, tipo (com ou sem etiqueta), tipo de volume, cor e situação (registrada ou rascunho), e por um texto (número da etiqueta, código SID ou nome do passageiro).
- Abro cada registro e vejo a foto, os dados da etiqueta ou a descrição, o aeroporto, a localização no mapa, quem registrou e quando.
- Baixo a ficha em PDF de uma bagagem registrada, com a foto, os dados ou as características, o mapa, as coordenadas, o aeroporto, quem registrou e quando e, na bagagem sem etiqueta, o QR code do código SID.
- Exporto o resultado da busca em planilha (CSV) com os mesmos filtros.
- Digito um número de etiqueta exato e vejo, em todo o país, por qual companhia, em que aeroporto, quando e em que posição aquela bagagem foi registrada; de outra companhia, não vejo a foto, o passageiro nem a ficha.
- Outra companhia não vê a lista, os registros nem as fichas da minha (RNF01); a busca nacional é a única exceção (RD22).

**HU37: Encaminhar a bagagem encontrada para entrega**

**Como** administrador ou funcionário da companhia aérea, **eu quero** encaminhar uma bagagem encontrada para uma empresa de entrega parceira, com os dados do passageiro, **para que** a bagagem chegue ao passageiro sem que eu precise mandar o BDO por fora, e eu acompanhe a entrega até o fim.

*Requisito(s) relacionado(s):* RF30, RD23, RI24, RF29, RF21, RF25, RNF01

*Critérios de aceite:*

- Na ficha de uma bagagem registrada, encaminho a bagagem para entrega: escolho uma das empresas de entrega parceiras da minha companhia e informo o número do processo (a referência do WorldTracer), o nome do passageiro, o endereço de entrega e, se tiver, o telefone e o e-mail. Na bagagem com etiqueta, o nome do passageiro já vem da etiqueta.
- A empresa escolhida recebe o BDO já confirmado, com a companhia, o número do processo, o passageiro e a etiqueta ou o código SID, e os motoristas dela recebem o aviso de bagagem nova (HU32).
- Com e-mail informado, o passageiro recebe um aviso de que a bagagem foi encontrada e será entregue pela empresa escolhida.
- Na ficha e na consulta, vejo em que etapa a entrega está: aguardando motorista, motorista designado, a caminho, entregue ou não entregue (nova tentativa a combinar). Não vejo quem é o motorista.
- Uma bagagem tem um encaminhamento ativo por vez. Posso cancelar o encaminhamento enquanto nenhum motorista tiver assumido a entrega; depois de cancelado, posso encaminhar de novo.
- Só encaminho para empresas parceiras, que o administrador da plataforma liga à minha companhia. Uma empresa de entrega não recebe bagagem de companhia que não seja parceira.
- Outra companhia não vê os encaminhamentos da minha, e a empresa de entrega não vê as bagagens da companhia além do BDO que recebeu (RNF01).

#### 5.3.5 Visitante

**HU38: Conhecer o Milebag e pedir uma demonstração**

**Como** responsável por uma empresa de entrega de bagagens ou por uma companhia aérea, **eu quero** entender pela página inicial do Milebag o que o sistema faz para a minha operação e pedir uma demonstração, **para que** eu decida se vale a pena conversar sem precisar de uma conta nem de uma ligação de vendas antes.

*Requisito(s) relacionado(s):* RF31, RI25, RNF01

*Critérios de aceite:*

- Ao abrir www.milebag.com.br, vejo a página de apresentação, não a tela de login. Quem já está logado vai direto para a sua área, e o app instalado do motorista continua abrindo no painel.
- “Entrar” fica sempre visível no topo da página, em qualquer ponto da rolagem e em qualquer tamanho de tela.
- A página explica o caminho da bagagem — da companhia que registra a mala encontrada até o comprovante de entrega e o fechamento da empresa — com telas reais do sistema, e mostra o que cada público ganha: a empresa de entrega e a companhia aérea.
- A página não mostra preços nem números de clientes, depoimentos ou resultados que o Milebag ainda não tem.
- Peço uma demonstração pelo formulário (nome, empresa, perfil, e-mail, telefone e mensagem opcionais, e consentimento para o contato) e recebo a confirmação na própria página. O pedido chega por e-mail à equipe do Milebag, com o meu e-mail como endereço de resposta.
- Posso também abrir o WhatsApp do Milebag direto pela página.
- Se o pedido não puder ser enviado, a página diz isso e oferece o WhatsApp; nunca mostra “enviado” sem ter enviado.
- A página funciona no celular e no computador, nos três idiomas do sistema, e fica parada para quem pede menos movimento.

## 6 DIAGRAMAS DE CLASSE

Diagramas de classes das principais entidades do sistema relacionadas ao domínio do sistema.

Figura 1: Diagrama de classes do domínio Milebag

![Diagrama de classes do domínio Milebag](imagens/diagrama-classes.png)

O diagrama segue a notação UML e cobre os três agrupamentos do domínio do sistema:

- **Acesso e multi-tenancy:** Tenant, PlanoAssinatura e ConviteAdministrador, e a hierarquia de usuários (Usuario, abstrata, especializada em Motorista, AdministradorTenant e AdministradorPlataforma por herança), refletindo o isolamento por tenant (RNF01) e o convite ao primeiro administrador (RF10).

- **Operação da entrega:** Bdo, Entrega, BagagemCarona, Trajeto (histórico reconstruído da viagem, composto por CalculoRota e CheckpointGps, RF03/RF04, substitui a antiga Viagem/snapshot congelado), AjusteViagem (correção aditiva do motorista, RF16), ComprovanteEntrega (POD, RF06), Ocorrencia, MotivoOcorrencia (RF07) e Mensagem (conversa motorista-passageiro por Telegram/e-mail, RF17/RD14).

- **Financeiro:** TabelaTarifa (RF08), PracaPedagio/PracaPedagioValor (RF11) e Fechamento/ItemFechamento (RF09).

As multiplicidades registram as regras de negócio centrais do domínio: uma Entrega possui no máximo um Trajeto (composição) e no máximo um ComprovanteEntrega; um Trajeto acumula um ou mais CalculoRota (o motorista pode recalcular a rota livremente durante a execução, RN02) e zero ou mais CheckpointGps (marcos de progresso e comprovante/ocorrência), consolidados em quilometragem final apenas no encerramento, sem que nenhum registro individual seja sobrescrito; um Bdo origina no máximo uma Entrega ou uma BagagemCarona; cada PracaPedagio mantém o histórico de valores vigentes em PracaPedagioValor (composição); cada Fechamento consolida vários ItemFechamento, um por entrega do motorista no período; e uma Entrega acumula zero ou mais Mensagem, nunca reescritas (RD14).

## 7 AMBIENTE DE PRODUÇÃO

Esta seção descreve o ambiente em que o sistema roda desde 19 de novembro de 2026, em www.milebag.com.br, e o ambiente de homologação, no mesmo servidor, em homolog.milebag.com.br. A hospedagem prevista no início, em máquina cedida pela empresa parceira, foi substituída por um servidor virtual privado (VPS) contratado na KingHost (seções 3.9 e 3.12).

### 7.1 Hardware

**Servidor**

VPS da KingHost com 6 vCPU, 7,8 GB de memória RAM e 166 GB de disco, virtualização Xen e sistema Ubuntu 24.04 LTS. O servidor tem 2 GB de área de troca (swap), firewall (ufw) que libera só SSH, HTTP e HTTPS, bloqueio de tentativas repetidas de acesso (fail2ban), atualizações de segurança automáticas e acesso administrativo somente por chave SSH.

**Dispositivos cliente**

- Motorista: smartphone com navegador atual, câmera e GPS. O aplicativo é uma aplicação web progressiva, instalada pela tela inicial, sem loja de aplicativos. A câmera é usada na foto da retirada e no comprovante; o GPS, nos registros do trajeto, do comprovante e do alerta de emergência. No iPhone, o aviso de BDO novo com o aplicativo fechado só funciona com o aplicativo instalado na tela inicial.

- Empresa de entrega, companhia aérea e administração da plataforma: computador ou celular com navegador atual. O funcionário da companhia usa o celular para fotografar as bagagens encontradas.

- Passageiro: qualquer navegador, para abrir o link “Acompanhe sua bagagem”, e o e-mail ou o Telegram, para a conversa com o motorista.

Não foram definidas versões mínimas de sistema operacional nem de navegador.

### 7.2 Software

Cada ambiente roda quatro contêineres:

| Componente                                           | Função no ambiente de produção                                                                                                                                            |
|------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| PostgreSQL 16                                        | Banco de dados, com Row Level Security forçada para isolar os tenants (RNF01) e migrações pelo Flyway                                                                     |
| API: Java 21 (Eclipse Temurin) com Spring Boot 3.3.4 | Regras de negócio, autenticação, leitura do telex do BDO, leitura das etiquetas (Tess4J e ZXing), relatórios em PDF (PDFBox) e envio de e-mails, mensagens e notificações |
| Valhalla                                             | Cálculo de rotas, distâncias e trechos com pedágio sobre o mapa de Goiás e das regiões de divisa (RF03, RF04)                                                             |
| Web: Caddy 2                                         | Serve a aplicação React e encaminha /api para a API na mesma origem, com HTTPS automático                                                                                 |

A aplicação do motorista depende de navegador com suporte a aplicação web progressiva, service worker (Workbox) e IndexedDB (Dexie.js), necessários para a operação offline (RNF02), e a Web Push, para o aviso de BDO novo (RF25).

### 7.3 Infraestrutura

- Docker Compose, com um projeto para a produção e outro para a homologação, cada um com banco, arquivos e segredos próprios (RNF07).

- Caddy na frente dos dois ambientes: obtém sozinho o certificado do Let’s Encrypt, redireciona milebag.com.br para www.milebag.com.br e encaminha homolog.milebag.com.br para a homologação.

- Implantação por script, com a versão identificada pelos commits da aplicação web e da API; a produção recusa uma versão que não tenha passado pela homologação. Em 01/12/2026, a produção estava na versão marcada com a tag v1.0.0.

- Fotos, comprovantes e logotipos enviados pelo aplicativo em volume Docker, com prefixo por tenant.

- Backup diário às 3h30 do banco (pg_dump) e dos arquivos, guardado por 14 dias no servidor e copiado para a máquina da desenvolvedora; um backup também é feito antes das implantações na produção.

- Conectividade móvel nas rotas dos motoristas, com as quedas absorvidas pelo modo offline (RNF02).

### 7.4 Serviços externos necessários

- Domínio milebag.com.br, registrado no Registro.br, com o DNS apontando para a VPS.

- Google Workspace: envio de e-mails (convites, avisos ao passageiro e pedidos de demonstração) por SMTP e leitura, por IMAP, das respostas dos passageiros.

- API de bots do Telegram, com webhook protegido por segredo, para a conversa com o passageiro.

- Servidor público do Nominatim, para localizar endereços, e BrasilAPI, para consultar o CEP.

- Mapas do OpenStreetMap no aplicativo e na ficha da bagagem, com a atribuição exigida pela ODbL.

- Serviços de Web Push dos navegadores, para as notificações aos motoristas.

- Let’s Encrypt, para o certificado TLS.

A leitura automática da caixa de e-mail de BDOs (RF21) está implementada, mas em 01/12/2026 não estava ligada na produção: nessa data, os BDOs entram pelo painel da empresa ou pelo encaminhamento da companhia aérea. Os custos desses serviços estão na seção 3.12.

## 8 ESPECIFICAÇÃO DE INTERFACE

Esta seção apresenta os protótipos de interface das principais telas do sistema, evoluindo de wireframes (baixa fidelidade) para mockups (alta fidelidade) com prototipação interativa, a partir das regras de interface RI01 a RI15 e do protótipo funcional em React já em desenvolvimento.

### 8.1 Ferramenta e metodologia

Os protótipos desta seção foram desenvolvidos no Figma, ferramenta definida pelo professor orientador para esta etapa do trabalho. Cabe registrar que a seção 3.11 deste documento define o Penpot como ferramenta de prototipação, por ser software de código aberto compatível com a restrição de orçamento zero da seção 3.9; o uso do Figma nesta seção é uma exceção pontual a essa decisão, e a inconsistência entre as duas seções fica registrada aqui para avaliação da orientação, sem alteração retroativa da decisão já aprovada na seção 3.11.

O processo seguiu duas etapas, ambas no Figma. Primeiro, a estrutura da interface foi definida em wireframes, sem cor ou tipografia, apenas organizando elementos, hierarquia da informação e fluxo de navegação (seção 8.3). Em seguida, cada tela evoluiu para um mockup de alta fidelidade (seção 8.4), aplicando a paleta de cores e a tipografia já em uso no protótipo funcional em React (Tailwind CSS: tons de azul para ações primárias, cinza para textos e bordas, verde para confirmação, vermelho para ocorrências e âmbar para avisos), finalizado com prototipação interativa que liga as cinco telas por conexões de clique, simulando a navegação real do aplicativo do motorista.

Antes de finalizar os mockups, as cinco telas (e as páginas correspondentes do protótipo funcional em React) foram revisadas contra o documento de diretrizes de usabilidade e acessibilidade do projeto (evidencias/ihc-diretrizes.md, baseado nas heurísticas de Nielsen, na ISO 9241 e na WCAG 2.1 nível AA). A revisão identificou três problemas de alta severidade, corrigidos tanto no código do protótipo quanto nos mockups: identificadores internos de requisitos e histórias (ex.: “HU06”, “RF21”, “FR-004”) apareciam em textos visíveis ao motorista, o que expõe vocabulário de implementação ao usuário final; textos de apoio usavam um tom de cinza claro demais (slate-400, contraste aproximado de 2,9:1, abaixo do mínimo de 4,5:1 exigido); e vários botões de ação tinham altura de toque abaixo dos 44×44 px mínimos recomendados para uso em campo com uma mão. Os mockups desta seção já refletem essas correções.

Além dessas correções, todas as cinco telas receberam uma barra de acessibilidade fixa, logo abaixo da barra de status, com três controles: diminuir o tamanho da fonte (“A−”), aumentar o tamanho da fonte (“A+”) e alternar o modo de alto contraste (“Alto contraste”). Os três controles têm 44 px de altura, seguem o mesmo alvo de toque mínimo aplicado ao restante da interface, e aparecem na mesma posição em todas as telas, reforçando a consistência de navegação e atendendo ao requisito de zoom e ajuste de contraste da WCAG 2.1 nível AA.

### 8.2 Telas selecionadas

Foram priorizadas as cinco telas que concentram o núcleo do fluxo do motorista, da atribuição da entrega ao fechamento financeiro:

| Tela                                                           | Persona   | HU / RF relacionados                                       | RI relacionadas        |
|----------------------------------------------------------------|-----------|------------------------------------------------------------|------------------------|
| Painel de entregas do dia                                      | Motorista | HU19, HU02, RF02, RF21                                     | RI13                   |
| Conferência do BDO por OCR                                     | Motorista | HU01, RF01                                                 | RI01                   |
| Tela da entrega em execução (rota, marcos, conversa e ligação) | Motorista | HU03, HU04, HU18, HU20, HU21, RF03, RF04, RF17, RF19, RF20 | RI03, RI12, RI14, RI15 |
| Comprovante de entrega (POD)                                   | Motorista | HU06, RF06                                                 | RI02                   |
| Relatório quinzenal                                            | Motorista | HU17, RF16                                                 | RI11                   |

### 8.3 Wireframes (baixa fidelidade)

Os wireframes representam apenas a estrutura das telas (organização dos elementos, hierarquia da informação e fluxo de navegação), sem tratamento visual.

Figura 2: Wireframe - Painel de entregas do dia

![Wireframe - Painel de entregas do dia](imagens/wireframe-01-painel-entregas.png)

Figura 3: Wireframe - Conferência do BDO por OCR

![Wireframe - Conferência do BDO por OCR](imagens/wireframe-02-conferencia-bdo.png)

Figura 4: Wireframe - Tela da entrega em execução

![Wireframe - Tela da entrega em execução](imagens/wireframe-03-tela-entrega.png)

Figura 5: Wireframe - Comprovante de entrega

![Wireframe - Comprovante de entrega](imagens/wireframe-04-comprovante-entrega.png)

Figura 6: Wireframe - Relatório quinzenal

![Wireframe - Relatório quinzenal](imagens/wireframe-05-relatorio-quinzenal.png)

### 8.4 Mockups (alta fidelidade) e prototipação interativa

Os mockups aplicam a identidade visual já em uso no protótipo funcional (seção 2.5) e já incorporam as correções de usabilidade e acessibilidade e a barra de acessibilidade descritas na seção 8.1. Cada tela foi construída dentro de uma moldura de smartphone, reproduzindo a interface real do aplicativo do motorista.

Figura 7: Mockup - Painel de entregas do dia

![Mockup - Painel de entregas do dia](imagens/mockup-01-painel-entregas.png)

Figura 8: Mockup - Conferência do BDO por OCR

![Mockup - Conferência do BDO por OCR](imagens/mockup-02-conferencia-bdo.png)

Figura 9: Mockup - Tela da entrega em execução

![Mockup - Tela da entrega em execução](imagens/mockup-03-tela-entrega.png)

Figura 10: Mockup - Comprovante de entrega

![Mockup - Comprovante de entrega](imagens/mockup-04-comprovante-entrega.png)

Figura 11: Mockup - Relatório quinzenal

![Mockup - Relatório quinzenal](imagens/mockup-05-relatorio-quinzenal.png)

A prototipação interativa liga as cinco telas simulando o fluxo real do motorista: da atribuição de um BDO no painel, passando pela captura e conferência do documento, pela execução da entrega com registro de marcos, até o comprovante de entrega e a conferência do relatório quinzenal. As ligações implementadas (clique, navegar) são:

| Origem                      | Elemento                                         | Destino                     |
|-----------------------------|--------------------------------------------------|-----------------------------|
| Painel de entregas          | Botão “+ Capturar BDO”                           | Conferência do BDO por OCR  |
| Painel de entregas          | Cartão “BDO GYN-40213”                           | Tela da entrega em execução |
| Conferência do BDO por OCR  | Link “← Minhas entregas”                         | Painel de entregas          |
| Conferência do BDO por OCR  | Botão “Confirmar BDO”                            | Painel de entregas          |
| Tela da entrega em execução | Link “← Painel de entregas”                      | Painel de entregas          |
| Tela da entrega em execução | Botão “Registrar comprovante de entrega”         | Comprovante de entrega      |
| Comprovante de entrega      | Link “← BDO GYN-40213”                           | Tela da entrega em execução |
| Comprovante de entrega      | Botão “Confirmar comprovante e encerrar entrega” | Painel de entregas          |
| Relatório quinzenal         | Link “← Painel de entregas”                      | Painel de entregas          |

O arquivo completo, com as páginas “Wireframes” e “Mockups” e as nove conexões de prototipação acima já configuradas (modo Prototype), está disponível em: https://www.figma.com/design/fVZjHajwTr3xSiBf0PRRYC

## 9 DESCRIÇÃO DO DESENVOLVIMENTO DO SISTEMA PROPOSTO

O Milebag foi desenvolvido entre 10 de agosto e 1º de dezembro de 2026 em quatro repositórios: o servidor (166 commits), a aplicação web (255 commits), a infraestrutura (59 commits) e a documentação (121 commits). A produção está no ar desde 19 de novembro de 2026, em www.milebag.com.br, e a homologação desde 20 de novembro, em homolog.milebag.com.br. A versão em produção foi marcada com a tag v1.0.0.

A Figura 12 mostra a arquitetura da solução. O aplicativo do motorista, o painel da empresa e a área da companhia aérea são a mesma aplicação React, servida pelo Caddy, com HTTPS, em contêineres Docker; o aplicativo guarda dados sem internet com Dexie e exibe mapas com Leaflet. As mensagens ao passageiro saem por e-mail e por um robô do Telegram, que também recebe as respostas. Os mapas e as rotas usam dados do OpenStreetMap, licenciados sob a Open Database License (ODbL), que exige a atribuição exibida no mapa (OpenStreetMap, 2026).

Figura 12: Arquitetura do Milebag

![Arquitetura do Milebag](imagens/arquitetura.png)

Cada empresa de entrega é um inquilino (tenant) de uma única instância da aplicação, com tabelas compartilhadas. O isolamento foi delegado ao próprio banco: o PostgreSQL permite políticas que restringem as linhas que cada consulta pode ler ou alterar, recurso conhecido como segurança em nível de linha (row-level security, RLS). Como superusuários, papéis com o atributo BYPASSRLS e o dono da tabela ignoram as políticas, salvo quando a RLS é forçada (PostgreSQL Global Development Group, 2026), a aplicação acessa o banco com um papel sem esses privilégios e que não é dono das tabelas, as migrações rodam com uma conta separada e as tabelas têm a RLS forçada. O identificador da empresa vem do token de autenticação e é gravado na sessão do banco no início de cada transação. Testes automatizados de vazamento entre empresas verificam essa garantia contra um PostgreSQL real. A RLS não elimina todos os riscos: dados protegidos por ela podem vazar por canais laterais, a partir do tempo de execução das consultas (Dar; Hershcovitch; Morrison, 2023), risco que o projeto não tratou.

No cálculo do pagamento, cada viagem guarda o histórico de rotas calculadas, os marcos de progresso e os pontos de GPS lidos durante o trajeto, inclusive os registrados sem internet. A quilometragem percorrida é calculada descartando leituras imprecisas e saltos impossíveis; quando a ida percorrida supera em mais de 5% a rota calculada, o pagamento usa o valor percorrido. Correções do motorista exigem justificativa e não apagam o valor original, e cada tentativa de entrega sem sucesso encerra a sua própria viagem e é paga a quem dirigiu.

As rotas são calculadas pelo Valhalla, de código aberto, sobre dados do OpenStreetMap (Valhalla, 2026), no próprio servidor e sem custo por consulta. Ele devolve alternativas com e sem pedágio, e os valores das praças vêm de uma tabela mantida por cada empresa. A conversão de endereços em coordenadas usa o servidor público do Nominatim, cuja política de uso limita a aplicação a uma requisição por segundo (OpenStreetMap Foundation, 2026); para um serviço multiempresa em produção, esse limite é insuficiente e pode explicar parte das falhas de localização observadas.

A entrada do BDO mudou ao longo do projeto. A proposta inicial previa fotografar o documento e lê-lo por reconhecimento óptico de caracteres (OCR), mas o leitor não reconhecia o formato do telex real do WorldTracer, e em 21 de novembro de 2026 a captura por foto foi substituída por um leitor do telex, aplicado aos BDOs recebidos por e-mail e aos colados ou digitados pela empresa no painel (CR-08). O OCR permaneceu na leitura da etiqueta das bagagens encontradas. O tratamento dos dados de passageiros segue a Lei Geral de Proteção de Dados Pessoais (Brasil, 2018): imagens reais de BDO não são versionadas nos repositórios, e o ambiente de homologação usa apenas dados de teste.

A empresa de entrega usa o painel web para incluir BDOs, acompanhar entregas e motoristas, configurar tarifas e praças de pedágio e gerar o fechamento quinzenal. A Figura 13 mostra a tela de entregas, capturada durante o teste automatizado de 22 de novembro de 2026, com dados fictícios da homologação. A lista mostra o número do documento, a base aeroportuária, o passageiro, o motorista responsável e a situação; a partir de cada linha, a empresa consulta quem assumiu a entrega, as viagens, as ocorrências e o comprovante.

Figura 13: Painel da empresa: inclusão de BDO e lista de entregas

![Painel da empresa: inclusão de BDO e lista de entregas](imagens/backoffice-entregas.png)

O motorista usa o aplicativo para assumir entregas, registrar a retirada, escolher a rota, registrar o trajeto e o comprovante, ou uma ocorrência quando a entrega não se concretiza. A Figura 14 reúne três telas, capturadas das gravações das sessões de uso: na retirada, o motorista fotografa a mala, que fica registrada com a localização; na escolha da rota, as alternativas aparecem com tempo, distância e indicação de pedágio; na viagem em andamento, ele registra os marcos “Estou a caminho” e “Cheguei”, que avisam o passageiro uma única vez, e pode abrir a navegação no Waze.

Figura 14: Aplicativo do motorista: retirada da bagagem, escolha da rota e viagem em andamento

![Aplicativo do motorista: retirada, rota e viagem](imagens/fluxo-motorista.png)

Na etapa final do projeto, o sistema passou a atender também as companhias aéreas (HU33 a HU37): os funcionários registram as bagagens encontradas pela foto da etiqueta ou, sem etiqueta, pela descrição guiada com código próprio; consultam o cadastro e buscam uma etiqueta em todo o país; e encaminham a bagagem a uma empresa de entrega parceira, que recebe o BDO já pronto. Entraram ainda o reagendamento, o alerta de emergência, o link “Acompanhe sua bagagem”, o aviso sonoro de BDO novo, a página institucional e a correção dos dados do passageiro.

A avaliação começou pelos testes automatizados. Na versão do servidor de 23 de novembro de 2026, a suíte executou 605 testes, sem falhas, erros ou casos ignorados, incluindo os testes de isolamento entre empresas contra PostgreSQL real, e a cobertura medida com JaCoCo foi de 67,7% das linhas e 63,7% dos ramos. Em 1º de dezembro de 2026, o servidor tinha 648 métodos de teste em 94 classes, e os 100 testes ligados às solicitações de mudança CR-01 a CR-08, executados nessa data, passaram. A aplicação web não tem testes automatizados além do teste de ponta a ponta da inclusão de BDO pelo painel, que passou em 22 de novembro, e de três testes unitários do cálculo da quilometragem percorrida. Antes disso, o percurso completo em homologação, em 24 e 25 de outubro, havia levado a 19 correções.

As sessões com os motoristas expuseram problemas que os testes automatizados não alcançavam. O Quadro 4 resume as observações, a evidência de cada uma e o encaminhamento dado.

Quadro 4: Observações das sessões de uso com motoristas em homologação

| Observação                                                             | Evidência                                                       | Encaminhamento                                                                    |
|------------------------------------------------------------------------|-----------------------------------------------------------------|-----------------------------------------------------------------------------------|
| Localização bloqueada no navegador durante a retirada                  | Aviso na tela; retirada registrada assim mesmo                  | Comportamento previsto; orientação exibida ao motorista                           |
| Endereço do BDO não localizado automaticamente                         | Pedido para marcar o destino no mapa, nas sessões de 22 e 23/11 | Destino marcado passou a ser reaproveitado (22/11); geocodificação segue pendente |
| Rotas exibidas sem nenhuma selecionada                                 | Gravação de P1, 22/11, 18h                                      | Aviso para escolher a rota e botão do Waze (22/11, 20h59)                         |
| Registro da entrega bloqueado por trajeto não iniciado ou já encerrado | Telas de erro de 22/11, 21h12 e 21h17                           | Entrega finalizada com viagem encerrada (21h30) e fluxo em passos (21h57)         |
| Necessidade de voltar ao topo da tela para registrar o marco           | Fala de P2, 22/11, 21h46                                        | Fluxo reorganizado em um passo por vez                                            |
| Botão de ligar para o passageiro não encontrado                        | Fala de P3, 23/11                                               | BDO de teste sem telefone; aviso a ser revisto                                    |
| Botão de iniciar a viagem sem resposta aparente                        | Fala de P3, 23/11                                               | Em investigação                                                                   |

A Figura 15 mostra o antes e o depois do problema mais grave: à esquerda, as mensagens que impediam o motorista de concluir a entrega na noite de 22 de novembro; à direita, a tela reorganizada em passos, já usada na sessão de 23 de novembro.

Figura 15: Erros de fluxo observados e tela reorganizada em passos

![Erros de fluxo e tela reorganizada em passos](imagens/correcao-fluxo.png)

As falas dos participantes também registraram aceitação. Diante da tela de rotas, P2 comentou que o mapa já mostrava “o ponto de saída e o ponto de chegada, aí fica top”, comparou a rota mais rápida com a rota com pedágio e concluiu a sequência abrindo o Waze. A localização do endereço, apontada na sondagem inicial como a falha mais frequente do documento, voltou a aparecer nas sessões de uso, nos dois dias de teste.

A avaliação com motoristas ocorreu em homologação, com BDOs de teste e poucas sessões, e não mediu tempo de tarefa nem satisfação por questionário; seus achados indicam problemas de uso, mas não permitem generalização. O leitor do telex entrou em uso em 21 de novembro, e sua acurácia com BDOs reais ainda não foi medida. Os critérios quantitativos da seção 3.13 também não foram medidos, porque dependem do teste piloto.

## 10 CONSIDERAÇÕES FINAIS

O trabalho partiu de um problema concreto: as empresas brasileiras de entrega de bagagens extraviadas recebem o BDO sem integração com a companhia aérea e não têm um registro que ligue o documento, o trajeto, o comprovante e o valor pago. O objetivo de desenvolver um sistema web multiempresa que cobrisse esse ciclo foi alcançado em homologação, e o sistema está publicado em www.milebag.com.br desde 19 de novembro de 2026. O Milebag lê o telex do WorldTracer recebido por e-mail ou incluído pela empresa, permite ao motorista registrar a retirada, escolher a rota com e sem pedágio, registrar o trajeto e comprovar a entrega, e gera o fechamento quinzenal, mantendo os dados de cada empresa isolados no próprio banco. Ao longo do projeto, o escopo passou a incluir as companhias aéreas, que registram as bagagens encontradas e as encaminham para entrega.

A principal contribuição é mostrar que a etapa documental e financeira da última milha de bagagens pode ser digitalizada sem integração eletrônica com as companhias aéreas, com software de código aberto e custos restritos à hospedagem, ao domínio e ao e-mail (R\$ 62,36 por mês), o que torna a solução acessível também às empresas locais. O objetivo da seção 3.3 só estará cumprido por completo com o teste piloto em operação real, que ainda não foi feito.

Como trabalhos futuros, propõem-se o teste piloto com a empresa parceira, com medição dos critérios de sucesso da seção 3.13; a medição da acurácia do leitor do telex com BDOs reais anonimizados; a ligação da caixa de e-mail de BDOs na produção; um questionário padronizado de usabilidade com os motoristas e a administração da empresa; uma instância própria de geocodificação, com cache dos endereços já resolvidos; testes automatizados da aplicação web; e a extensão do sistema a outras bases aeroportuárias e empresas assinantes.

## REFERÊNCIAS

ARORA, Srishti; CHOUDHARY, Vivek; KIREYEV, Pavel. Don’t Fake It If You Can’t Make It: Driver Misconduct in Last-Mile Delivery. **Management Science**, v. 71, n. 5, p. 3790-3808, 2025. DOI: 10.1287/mnsc.2023.01829.

BRASIL. Lei nº 13.709, de 14 de agosto de 2018. Lei Geral de Proteção de Dados Pessoais (LGPD). **Diário Oficial da União**: seção 1, Brasília, DF, 15 ago. 2018. Disponível em: https://www.planalto.gov.br/ccivil_03/\_ato2015-2018/2018/lei/l13709.htm. Acesso em: 23 nov. 2026.

DAR, Chen; HERSHCOVITCH, Moshik; MORRISON, Adam. RLS Side Channels: Investigating Leakage of Row-Level Security Protected Data Through Query Execution Time. **Proceedings of the ACM on Management of Data**, v. 1, n. 1, p. 1-25, 2023. DOI: 10.1145/3588943.

INTERNATIONAL AIR TRANSPORT ASSOCIATION (IATA). **Baggage tracking**. Montreal: IATA, 2026. Disponível em: https://www.iata.org/en/programs/ops-infra/baggage/baggage-tracking. Acesso em: 23 nov. 2026.

KUSNADI, Iman; NAWANGPALUPI, Catharina Badra; SITOMPUL, Carles. Smart contract technology for digitalization and automation proof of delivery in supply chain management. **International Journal of Economics, Business and Accounting Research (IJEBAR)**, v. 9, n. 3, set. 2025. DOI: 10.29040/ijebar.v9i3.17947.

MABABA, Jonilo C.; TERADA, Aki; CAPUNO, Nicole Frankie; MASANQUE, Ryan Matthew. OnWay: web and mobile-based delivery management system. In: SOUTH AMERICAN INTERNATIONAL CONFERENCE ON INDUSTRIAL ENGINEERING AND OPERATIONS MANAGEMENT, 5., 2024, Bogotá. **Proceedings** \[...\]. \[S. l.\]: IEOM Society International, 2024. DOI: 10.46254/sa05.20240123.

OLIVEIRA, Carlos Eduardo de et al. Aplicativo de gestão de transporte rodoviário. **Anais da Mostra Nacional de Iniciação Científica e Tecnológica Interdisciplinar (MICTI)**, v. 1, n. 12, 2021. DOI: 10.21166/micti.v1i1.1698.

ONFLEET. **Last mile delivery software for dispatch and route management**. \[S. l.\]: Onfleet, 2026. Disponível em: https://onfleet.com/. Acesso em: 26 nov. 2026.

OPENSTREETMAP FOUNDATION. **Nominatim usage policy (aka geocoding policy)**. \[S. l.\]: OSMF, 2026. Disponível em: https://operations.osmfoundation.org/policies/nominatim/. Acesso em: 26 nov. 2026.

OPENSTREETMAP. **Copyright and license**. \[S. l.\]: OpenStreetMap Foundation, 2026. Disponível em: https://www.openstreetmap.org/copyright. Acesso em: 26 nov. 2026.

PEFFERS, Ken; TUUNANEN, Tuure; ROTHENBERGER, Marcus A.; CHATTERJEE, Samir. A Design Science Research Methodology for Information Systems Research. **Journal of Management Information Systems**, v. 24, n. 3, p. 45-77, 2007. DOI: 10.2753/mis0742-1222240302.

POSTGRESQL GLOBAL DEVELOPMENT GROUP. **PostgreSQL 16 documentation**: 5.8. Row security policies. \[S. l.\]: PostgreSQL, 2026. Disponível em: https://www.postgresql.org/docs/16/ddl-rowsecurity.html. Acesso em: 23 nov. 2026.

SANTOSO, Andhini Rahma; UNTORO, Meida Cahyo; KARNILA, Sri; EFFENDI, Yutika Amelia. Evaluation of usability and user interface design on Vokasiku mobile application using think aloud. In: INTERNATIONAL CONFERENCE ON RESEARCH ADVANCES IN ENGINEERING AND TECHNOLOGY (ITechCET), 2022, Kerala. **AIP Conference Proceedings**, v. 3059, 060005, 2024. DOI: 10.1063/5.0194866.

SILVA, Vasco; AMARAL, António; FONTES, Tânia. Sustainable Urban Last-Mile Logistics: A Systematic Literature Review. **Sustainability**, v. 15, n. 3, p. 2285, 2023. DOI: 10.3390/su15032285.

SITA. **SITA Baggage IT Insights 2025**: more air passengers than ever with one of the lowest rates of mishandled baggage thanks to tech investments. Genebra: SITA, 12 jun. 2025. Disponível em: https://www.sita.aero/pressroom/news-releases/more-air-passengers-than-ever-with-one-of-the-lowest-rates-of-mishandled-baggage-thanks-to-tech-investments/. Acesso em: 26 nov. 2026.

SITA. **SITA WorldTracer® Bag Delivery Service**: manage and track delivery of delayed bags with local couriers. Genebra: SITA, 2020. Disponível em: https://www.sita.aero/globalassets/docs/use-cases/sita-worldtracer-bag-delivery-service.pdf. Acesso em: 23 nov. 2026.

TABIM, Verônica Maurer; FRANCO, Cíntia Wilke; HOERDE, João Pedro. Digital transformation in e-commerce logistics: a case study on the digital maturity of the last-mile area. **Brazilian Journal of Operations & Production Management**, v. 21, n. 1, p. 1641, 2024. DOI: 10.14488/bjopm.1641.2024.

VALHALLA. **Valhalla docs**. \[S. l.\]: Valhalla, 2026. Disponível em: https://valhalla.github.io/valhalla/. Acesso em: 23 nov. 2026.

## APÊNDICE A – TÍTULO DO APÊNDICE (OPCIONAL)

Documento a parte do texto, mas que o complementa e agrega valor ao trabalho produzido. Esse documento deve ser produzido pelo mesmo autor ou autores do trabalho apresentado.

## ANEXO A – TÍTULO DO ANEXO (OPCIONAL)

Documento a parte do texto, mas que o complementa e agrega valor ao trabalho produzido. Esse documento NÃO DEVE ser produzido pelo mesmo autor ou autores do trabalho apresentado. Trata-se de um documento ou parte de um documento produzido por outro autor, que foi anexado ao trabalho com o objetivo de enriquecer o conteúdo apresentado.

NÃO ESQUECER DE REFERENCIAR DEVIDAMENTE O DOCUMENTO ANEXADO.
