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

## 1 Introdução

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
- Projetar e implementar a extração automática dos dados do BDO por reconhecimento óptico de caracteres, com conferência assistida;
- Implementar o cálculo de distância, rota e pedágio por meio de serviço de mapas, com congelamento dos valores utilizados no pagamento;
- Implementar o registro do comprovante de entrega com fotografia, data, hora e geolocalização;
- Implementar o motor de tarifas parametrizável por tenant, por motorista e por região, e a emissão automática dos relatórios periódicos de pagamento e de reembolso de pedágios;
- Validar a solução por meio de teste piloto em operação real e avaliar os resultados frente aos critérios de sucesso definidos.

### 1.4 Justificativa

A escolha do tema se justifica pela distância entre as ferramentas hoje disponíveis e a forma como a operação brasileira efetivamente acontece.

No mercado nacional já existe o AtivMob, plataforma de registro e gestão de atividades em campo (entregas, coletas, visitas e inspeções) efetivamente utilizada por empresas que prestam o serviço de devolução de bagagens. Trata-se de solução madura na camada de campo: caixa de atividades do motorista, rastreamento em tempo real, foto de comprovante na baixa, registro de ocorrências, formulários configuráveis e vínculo do usuário por convite do administrador. No plano internacional, a SITA oferece o WorldTracer Bag Delivery Service, que recebe eletronicamente a ordem de entrega da companhia aérea e mantém aplicativo do motorista com assinatura de recebimento.

Nenhuma das duas soluções, contudo, cobre o trecho aqui delimitado de ponta a ponta. O WorldTracer BDS pressupõe integração eletrônica direta com o sistema da companhia aérea, condição que raramente se verifica na relação com o operador brasileiro de entrega, seja ele de grande porte ou local: ele recebe o BDO passivamente, por e-mail ou impresso no balcão, sem acesso à API da companhia aérea. O AtivMob, por ser uma plataforma horizontal de atividades, não interpreta o telex do WorldTracer nem lê automaticamente o e-mail em que ele chega, não conhece a figura da bagagem carona, não aplica tabelas de tarifa negociadas caso a caso e não produz o fechamento financeiro do período. O resultado prático é conhecido: a empresa digitaliza a etapa de campo e mantém, em paralelo, as mesmas planilhas de sempre para a etapa documental e financeira. As empresas que não adotaram aplicativo algum seguem com toda a operação no WhatsApp e em planilhas.

A originalidade da proposta está no recorte e no modelo de entrega. No recorte, porque o Milebag não pretende ser mais um gestor genérico de atividades, e sim um sistema verticalizado no domínio da bagagem irregular, aderente ao documento que a companhia aérea de fato entrega ao operador no Brasil. No modelo, porque a arquitetura multi-tenant permite que empresas de qualquer porte assinem o serviço e comecem a operar em poucas horas, inclusive as locais, que não sustentariam uma implantação dedicada, compartilhando a mesma infraestrutura sem compartilhar dados. A proposta atende aos dois perfis de operação: quem já usa aplicativo passa a ter uma experiência completamente diferente, que vai até o fechamento financeiro; quem ainda opera pelo WhatsApp percebe uma grande diferença em organização e comodidade. A atualidade do tema, por fim, é reforçada pela exigência regulatória de rastreamento da devolução e pela consolidação do modelo SaaS como forma predominante de distribuição de software corporativo.

### 1.5 Procedimentos metodológicos

Quanto à natureza, a pesquisa é aplicada; quanto aos objetivos, exploratória e descritiva; quanto ao procedimento, caracteriza-se como pesquisa-desenvolvimento, com estudo de caso em uma empresa de entrega domiciliar de bagagens sediada em Goiânia. O levantamento de requisitos combinou entrevistas semiestruturadas com a administração e com motoristas, observação direta da operação no aeroporto e análise documental de BDOs reais. O desenvolvimento seguiu abordagem iterativa e incremental, com validação de cada incremento em campo antes do início do seguinte.

---

## 2 Escopo do projeto

### 2.1 Situação atual

O processo em estudo começa quando a companhia aérea localiza a bagagem irregular, confirma sua chegada ao aeroporto de destino e a libera para devolução, emitindo o BDO. A partir desse ponto, a empresa terceirizada assume a responsabilidade operacional: retira as malas, organiza as rotas do dia, executa os deslocamentos, entrega ao passageiro e devolve à contratante a comprovação do serviço prestado.

Hoje, esse trecho é conduzido sem sistema próprio. O BDO chega por e-mail à caixa de entrada da empresa terceirizada e, em paralelo ou como reforço, impresso no balcão do aeroporto, mas em nenhum dos dois casos os dados são aproveitados automaticamente: alguém ainda lê o e-mail ou o papel e digita os campos em planilhas. Daí em diante, há dois cenários. Parte das empresas do setor repassa o BDO ao AtivMob, adaptado para padronizar a baixa da atividade e o rastreamento em campo, o que resolve a visibilidade da execução, mas mantém intactos os dois gargalos administrativos: a entrada dos dados do BDO continua manual, mesmo quando o documento já chega em formato digital, e a apuração do pagamento permanece fora do sistema, porque o aplicativo não atende a parte financeira. As demais empresas não usam aplicativo algum e registram toda a operação pelo WhatsApp, com fotos e planilhas: os endereços são digitados em planilhas, as rotas são montadas pela experiência do motorista e os comprovantes trafegam como fotografias nas conversas.

Do lado da companhia aérea, as bagagens encontradas que ainda não reencontraram o dono são fotografadas e enviadas a um grupo de WhatsApp. Não há cadastro pesquisável dessas malas nem vínculo entre a foto e a entrega que virá depois.

Não existe, nesse cenário, um registro único e auditável que ligue a bagagem encontrada, o documento emitido pela companhia aérea, o percurso efetivamente realizado, a prova de entrega e o valor pago ao motorista. É essa cadeia que o projeto se propõe a fechar.

### 2.2 Objetivos do sistema

#### 2.2.1 Digitalizar a entrada da ordem de entrega

Substituir a digitação manual por duas vias complementares: o recebimento automático do BDO por e-mail, via principal, que lê o telex do WorldTracer diretamente da caixa de entrada de cada empresa assinante e registra a entrega sem exigir conferência prévia; e a captura fotográfica do BDO com extração automática dos campos por reconhecimento óptico de caracteres, via de contingência para quando o recebimento automático falhar ou atrasar, mantendo tela de conferência obrigatória (o reconhecimento sugere, o operador confirma) e preservando a imagem original anexada ao registro como prova documental.

#### 2.2.2 Tornar o cálculo do pagamento auditável

Reconstruir, ao longo da execução da viagem, o trajeto real percorrido (cálculos de rota e checkpoints de GPS), consolidando quilometragem de ida e volta, praças de pedágio e tempo estimado apenas no encerramento da entrega, de modo que o valor pago seja sempre reconstituível a partir desse trajeto registrado, e não de uma nova consulta ao serviço de mapas feita depois.

#### 2.2.3 Dar autonomia operacional ao motorista

Permitir a autoatribuição de qualquer BDO disponível (recém-fotografado pelo próprio motorista ou já recebido automaticamente por e-mail), a escolha entre as rotas alternativas sugeridas pelo serviço de mapas ou o traçado de rota própria, e o registro de ocorrências padronizadas quando a entrega não se concretiza.

#### 2.2.4 Comprovar a entrega ao passageiro

Encerrar o ciclo apenas mediante registro do comprovante de entrega com fotografia do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas, disponibilizando esse conjunto para prestação de contas à companhia aérea.

#### 2.2.5 Operar como serviço multiempresa

Atender, em uma única instância da aplicação, a diversas empresas de entrega, cada uma com seus motoristas, bases aeroportuárias, contratos e tabelas de tarifa, sem que os dados de uma sejam acessíveis a outra e sem necessidade de implantação dedicada.

### 2.3 Análise das soluções existentes no mercado

O levantamento identificou três categorias de solução concorrentes ou parcialmente concorrentes: a plataforma vertical da própria indústria aérea (WorldTracer BDS), as plataformas horizontais de gestão de atividades em campo, categoria em que se destaca o AtivMob, por já ser utilizado pelas empresas do setor, e as plataformas genéricas de last mile, voltadas ao comércio eletrônico.

**Quadro 1: Comparativo entre as soluções de mercado e o Milebag**

| Característica | AtivMob | WorldTracer BDS (SITA) | Milebag (proposto) |
|---|---|---|---|
| Origem da ordem de serviço | Cadastro manual ou integração pontual | Integração eletrônica com a cia. aérea | E-mail automático (leitura do telex); foto com OCR como contingência |
| Leitura do telex WorldTracer | Não possui | Não se aplica (dado nativo) | Sim: automática por e-mail (sem conferência) ou por foto (com conferência assistida) |
| Verticalização no domínio bagagem | Não (plataforma horizontal) | Sim | Sim |
| Rastreamento em tempo real | Sim | Sim | Sim |
| Comprovante de entrega (POD) | Sim | Sim | Sim, com foto e geolocalização |
| Registro de ocorrências | Sim, configurável | Sim | Sim, com reabertura do BDO |
| Modo offline | Sim | Parcial | Sim, com sincronização automática |
| Tarifa por motorista e região | Não | Não | Sim, parametrizável por tenant |
| Bagagem carona | Não | Não | Sim, com km complementar |
| Fechamento financeiro do período | Não | Não | Sim, entregas e pedágios separados |
| Modelo de entrega | Assinatura | Contrato com associados IATA | SaaS multi-tenant por assinatura |
| Autonomia de configuração do cliente | Parcial | Baixa | Alta (parametrização por tenant) |

Duas conclusões orientam o projeto. A primeira é funcional: o diferencial defensável não está em rastrear motoristas (função já bem resolvida pelo AtivMob), mas em ligar o documento da companhia aérea ao pagamento do motorista dentro de um mesmo sistema. A segunda é arquitetural: como o AtivMob não expõe API pública documentada e, ainda que expusesse, não cobriria as camadas documental e financeira, optou-se por replicar nativamente as boas práticas de campo já consagradas por ele, evitando dependência de terceiro em um processo central da operação.

### 2.4 Modelo SaaS multi-tenant adotado

No Milebag, cada empresa terceirizada de entrega constitui um tenant. Todos os tenants são atendidos por uma única instância da aplicação e por um único banco de dados, no qual as tabelas do domínio carregam um discriminador de propriedade e o isolamento é imposto por políticas de segurança em nível de linha (Row Level Security), ativadas a partir da identidade do tenant contida no token de autenticação.

**Quadro 2: Estratégias de isolamento em aplicações multi-tenant**

| Estratégia | Descrição | Vantagens | Motivo da não adoção |
|---|---|---|---|
| Banco por tenant | Uma base de dados isolada para cada empresa | Isolamento físico e restauração individual | Custo e esforço de manutenção multiplicados a cada assinante, inviáveis para as empresas locais |
| Esquema por tenant | Base única com um schema por empresa | Bom isolamento e migração controlada | Degradação da manutenção conforme cresce o número de tenants |
| Tabelas compartilhadas (adotada) | Base e esquema únicos, com coluna discriminadora e Row Level Security | Menor custo por tenant, atualização única e provisionamento imediato | - |

São consequências diretas dessa decisão: o provisionamento de uma nova empresa não exige implantação de infraestrutura, apenas a criação do registro do tenant e o convite ao primeiro administrador; a evolução do sistema é aplicada simultaneamente a todos os assinantes; e o isolamento passa a ser responsabilidade explícita da camada de dados e da camada de autenticação, tornando-se requisito não funcional crítico, verificado por testes automatizados de vazamento entre tenants.

A parametrização por tenant abrange tabelas de tarifa, motivos de ocorrência, campos obrigatórios no formulário de baixa, bases aeroportuárias, companhias aéreas atendidas, periodicidade do fechamento e identidade visual dos relatórios. A comercialização prevê planos de assinatura diferenciados por número de motoristas ativos e volume mensal de BDOs processados.

### 2.5 Tecnologias utilizadas

**Quadro 3: Tecnologias previstas para o desenvolvimento**

| Camada | Tecnologia | Justificativa |
|---|---|---|
| Linguagem do back-end | Java 21 (LTS) | Domínio prévio da desenvolvedora; tipagem forte, maturidade da plataforma e suporte de longo prazo |
| Serviço de aplicação | Spring Boot 3 (Spring MVC) | Arquitetura em camadas, injeção de dependências e filtros e interceptadores que permitem estabelecer o contexto de tenant a cada requisição |
| Persistência | Spring Data JPA com Hibernate | Mapeamento objeto-relacional e suporte a filtros aplicados de forma transversal às entidades do domínio |
| Versionamento do banco | Flyway | Migrações versionadas aplicadas de uma só vez a todos os tenants, coerentes com a base compartilhada |
| Segurança | Spring Security com JWT contendo claim de tenant | Autenticação, autorização por perfil e propagação da identidade do tenant a todas as camadas |
| Build e dependências | Maven | Padronização do ciclo de compilação, testes e empacotamento |
| Aplicação web (back-office) | React com TypeScript | Domínio prévio da desenvolvedora; interface responsiva para o administrador do tenant e para o provedor, com tipagem estática nas regras de exibição de valores |
| Aplicação do motorista | Aplicação web progressiva (PWA) em React | Instalável no dispositivo, com acesso à câmera e ao GPS e armazenamento local para operação offline, sem custo de publicação em lojas |
| Banco de dados | PostgreSQL com PostGIS | Integridade referencial, suporte a dados geográficos e Row Level Security nativo, base do isolamento entre tenants |
| OCR | Tesseract OCR 5 (Apache 2.0) com Tess4J | Motor de código aberto executado no próprio servidor, sem custo por página e treinável para o padrão monoespaçado do telex WorldTracer |
| Rotas e pedágios | Valhalla ou OSRM sobre dados do OpenStreetMap | Rotas alternativas, quilometragem e tempo estimado sem custo por requisição; identificação dos trechos com pedágio, cujos valores vêm de tabela parametrizável por tenant |
| Armazenamento de imagens | Volume em disco com prefixo por tenant, migrável para SeaweedFS | Segregação das imagens de BDO e de comprovantes, com acesso encapsulado em repositório que permite troca posterior por armazenamento de objetos compatível com S3 |
| Relatórios | Apache PDFBox ou JasperReports Library | Emissão dos relatórios periódicos de entregas e de pedágios com identidade visual por tenant |
| Testes | JUnit 5, Mockito e Testcontainers | Testes unitários, de integração e de isolamento entre tenants contra instância real do PostgreSQL |
| Documentação da API | OpenAPI (Springdoc) | Especificação gerada a partir do código, atendendo ao requisito de API documentada |
| Infraestrutura | Contêineres Docker; no piloto, em servidor local da empresa parceira | Padronização de ambiente e implantação reprodutível, sem custo de nuvem no piloto e com caminho de migração para escalonamento horizontal na expansão |

### 2.6 Delimitação do escopo do sistema

Não integram esta versão: integração eletrônica direta com os sistemas das companhias aéreas; emissão de documentos fiscais; processamento de cobrança automática das assinaturas por meio de gateway de pagamento; roteirização automática com otimização de múltiplas paradas; aplicativo destinado ao passageiro final; e tratamento de indenizações por extravio definitivo, matéria alheia ao trecho operacional delimitado.

---

## 3 TAP: Termo de Abertura do Projeto

### 3.1 Identificação do projeto

- **Nome do Projeto:** Milebag – Gestão de Última Milha de Bagagens
- **Código/ID do Projeto:** MLB-2026-01
- **Cliente/Organização:** Empresa terceirizada de entrega domiciliar de bagagens sediada em Goiânia (GO), participante do estudo de caso; no modelo SaaS, as demais empresas de entrega assinantes do serviço.
- **Patrocinador (Sponsor):** Direção da empresa Mile Hub Ltda, Inácio Barros Brito.
- **Gerente do Projeto:** Marillia Braz Neves Brito
- **Equipe do Projeto:**
  - Marillia Braz Neves Brito – Gerente do projeto, analista e desenvolvedora full-stack (back-end, front-end e banco de dados).
  - Professor(a) orientador(a) – Orientação técnica e acadêmica.
  - Administração da empresa parceira – Fornecimento de requisitos e validação das regras de negócio.
  - Motoristas da empresa parceira – Validação em campo e teste de usabilidade.
- **Data de Início:** 10/08/2026
- **Data Prevista de Término:** 07/12/2026
- **Versão do Documento:** 1.1

| Versão | Data | Alteração | Aprovação |
|---|---|---|---|
| 1.0 | 10/08/2026 | Versão inicial | — |
| 1.1 | 01/12/2026 | CR-08: a captura do BDO por fotografia (RF01, HU01) foi substituída pela inclusão do BDO pela empresa no painel; o recebimento por e-mail (RF21) continua. | Gerente do projeto em 21/11/2026; aceite do patrocinador pendente |

### 3.2 Contexto e justificativa

O extravio temporário de bagagens é ocorrência rotineira no transporte aéreo. Quando a mala não embarca no mesmo voo do passageiro, a companhia aérea registra a irregularidade no WorldTracer, sistema padrão da IATA, e assume a obrigação de devolvê-la no endereço indicado. Localizada e liberada a bagagem, a devolução domiciliar é executada por empresas de entrega, de grande porte ou locais, que terceirizam o serviço dos motoristas, mantêm esses motoristas em base nos aeroportos e operam sob contrato com uma ou mais companhias.

No cenário brasileiro, a ordem de entrega chega à empresa terceirizada por dois canais: o telex do WorldTracer, enviado por e-mail à caixa de entrada da própria empresa, e o mesmo documento impresso no balcão da companhia aérea, conhecido no setor como BDO (Baggage Delivery Order), o impresso funciona, na prática, como confirmação física e reforço para quando o canal digital falha ou atrasa. Mesmo quando o BDO já chega digitalizado por e-mail, nenhuma ferramenta hoje disponível o registra automaticamente: alguém da equipe ainda lê o e-mail e digita os dados manualmente. A partir daí, parte das empresas repassa o BDO a um aplicativo de atividades em campo adaptado à operação, que não atende a parte financeira; as demais nem usam aplicativo e registram tudo pelo WhatsApp, com fotografias e planilhas. Em ambos os casos, os dados do passageiro e o endereço são redigitados; a quilometragem é consultada avulsamente em aplicativos de mapa; e a apuração do que se deve pagar a cada motorista é remontada manualmente ao final de cada período. Já as bagagens encontradas que não reencontraram o dono são fotografadas e enviadas a um grupo de WhatsApp, onde a informação se perde no fluxo das conversas.

Desse arranjo decorrem o retrabalho e o erro na entrada de dados, a ausência de rastreabilidade do cálculo do pagamento, a fragilidade da prova de entrega, exigida pela contratante em caso de contestação e cada vez mais relevante diante da Resolução 753 da IATA, e a demora na devolução das malas sem dono identificado. Soma-se a isso o problema de acesso à tecnologia: as empresas que executam esse serviço no Brasil vão das de grande porte às locais, todas com motoristas terceirizados; as que já usam aplicativo seguem sem ferramenta para o financeiro, e as que não usam, em geral sem estrutura de tecnologia da informação própria, não sustentariam uma solução instalada individualmente. O projeto Milebag propõe uma aplicação web em modelo SaaS multi-tenant que digitaliza esse trecho de última milha, ligando o documento emitido pela companhia aérea ao pagamento do motorista dentro de um mesmo sistema.

### 3.3 Objetivo do projeto

Desenvolver uma aplicação web em arquitetura SaaS multi-tenant para a gestão da última milha da devolução de bagagens extraviadas, cobrindo o ciclo que se inicia na liberação da bagagem pela companhia aérea e se encerra na comprovação documental da entrega ao passageiro e no consequente fechamento financeiro quinzenal, atendendo simultaneamente a múltiplas empresas de entrega com isolamento de dados e parametrização independente.

O objetivo será considerado alcançado quando o sistema estiver implantado e validado em teste piloto com uma empresa de entrega em operação real, até 7 de dezembro de 2026, conforme os critérios de sucesso definidos na seção 3.13.

### 3.4 Benefícios esperados

- Eliminar a redigitação dos dados do passageiro e do endereço, reduzindo o retrabalho e o erro na entrada de dados.
- Tornar o cálculo do pagamento auditável, por meio do congelamento da quilometragem e dos pedágios no início da viagem.
- Encerrar a divergência recorrente entre o valor apurado pela empresa e o esperado pelo motorista.
- Fortalecer a prova de entrega, com fotografia, identificação do recebedor, data, hora e geolocalização.
- Centralizar em um único registro o documento da companhia aérea, o percurso realizado, o comprovante e o valor pago.
- Reduzir o tempo de apuração do fechamento quinzenal de pagamentos e de reembolso de pedágios.
- Tirar do grupo de WhatsApp o registro das bagagens encontradas sem dono identificado, tornando-as pesquisáveis no cadastro da companhia aérea e na busca nacional.
- Viabilizar o acesso de empresas de qualquer porte à solução, sem implantação dedicada: quem já usa aplicativo ganha a camada documental e financeira que faltava; quem opera pelo WhatsApp ganha organização e comodidade desde o primeiro dia.

### 3.5 Escopo de alto nível

**Incluído no projeto**

- Cadastro de empresas assinantes (tenants), planos, assinaturas e usuários.
- Captura do BDO por fotografia, com extração automática dos campos por OCR e conferência assistida.
- Autoatribuição da entrega pelo motorista no momento da captura do documento.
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

**Fora do escopo**

- Integração eletrônica direta com os sistemas das companhias aéreas.
- Emissão de documentos fiscais.
- Cobrança automática das assinaturas por meio de gateway de pagamento.
- Roteirização automática com otimização de múltiplas paradas.
- Atendimento amplo ao passageiro final (call center, avaliação do motorista pelo passageiro, conta de usuário para o passageiro); a troca de mensagens vinculada a uma entrega específica (RF17) é a única exceção viabilizada, decidida em sessão de trabalho de 2026-09-08.
- Tratamento de indenizações por extravio definitivo.
- Etapas anteriores da cadeia (check-in, manuseio em solo e localização da bagagem pela companhia aérea).

### 3.6 Requisitos de alto nível

| ID | Requisito | Descrição |
|---|---|---|
| RF01 | Capturar imagem do BDO (via de contingência) · **substituído na v1.1 (CR-08)** | O sistema deverá permitir o registro do BDO por fotografia, com extração automática dos campos do padrão WorldTracer e tela de conferência obrigatória, para quando o recebimento automático (RF21) falhar ou atrasar. |
| RF02 | Autoatribuir a entrega | O motorista deverá poder atribuir a si mesmo qualquer BDO disponível (recém-capturado por fotografia ou já recebido automaticamente por e-mail, RF21). |
| RF03 | Calcular a rota da entrega | O sistema deverá calcular distância, tempo e trechos com pedágio por meio de serviço de rotas de código aberto sobre dados do OpenStreetMap, permitindo a escolha de rota alternativa ou o traçado de rota própria. |
| RF04 | Registrar o trajeto real da viagem | O sistema deverá permitir o recálculo livre da rota durante a execução e registrar o trajeto percorrido (cálculos de rota e checkpoints de GPS), consolidando quilometragem e pedágios no encerramento como base do pagamento. |
| RF05 | Vincular bagagem carona | O sistema deverá permitir vincular bagagens adicionais a uma entrega principal, remunerando apenas a quilometragem complementar. |
| RF06 | Registrar o comprovante de entrega | O sistema deverá registrar foto do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas. |
| RF07 | Registrar ocorrências de entrega | O sistema deverá permitir registrar ocorrências padronizadas quando a entrega não se concretizar, com reabertura do BDO. |
| RF08 | Configurar tabelas de tarifa | O sistema deverá permitir configurar tarifas por tenant, por motorista e por região, incluindo valores fixos e por quilômetro. |
| RF09 | Gerar o fechamento quinzenal | O sistema deverá emitir relatórios periódicos de pagamento de entregas e de reembolso de pedágios. |
| RF10 | Gerenciar empresas assinantes | O sistema deverá permitir o cadastro de empresas assinantes, planos e usuários, com convite ao primeiro administrador do tenant. |
| RF11 | Cadastrar praças de pedágio | O sistema deverá permitir o cadastro das praças de pedágio e de seus valores por tenant, aplicados sempre em ida e volta. |
| RNF01 | Isolar os dados entre tenants | Os dados de uma empresa não poderão ser acessíveis a outra, com isolamento imposto em nível de linha no banco de dados. |
| RNF02 | Operar sem conexão | A aplicação do motorista deverá operar sem conexão, sincronizando automaticamente quando a rede for restabelecida. |
| RNF03 | Proteger o acesso e os dados pessoais | Autenticação por token, autorização por perfil e tratamento dos dados pessoais do passageiro conforme a LGPD. |
| RNF04 | Utilizar a aplicação em campo | A interface do motorista deverá ser utilizável em smartphone, durante a rota e com o mínimo de toques por entrega. |
| RNF05 | Documentar a interface de programação | A interface de programação deverá ser documentada em padrão OpenAPI. |

### 3.7 Principais entregas e marcos

| Entrega | Descrição | Previsão |
|---|---|---|
| Levantamento e modelagem | Entrevistas com administração e motoristas, análise de BDOs reais, requisitos, diagramas de classe e modelo de dados | 04/09/2026 |
| Protótipo e ambiente | Protótipos de baixa fidelidade e ambiente de desenvolvimento em contêineres com banco, serviço de rotas e OCR locais | 18/09/2026 |
| MVP | Primeira versão funcional: captura do BDO com OCR, cálculo de rota e comprovante de entrega | 30/10/2026 |
| Módulo financeiro | Motor de tarifas parametrizável, cadastro de pedágios e relatórios do fechamento quinzenal | 13/11/2026 |
| Teste piloto | Validação em operação real e correções decorrentes | 27/11/2026 |
| Entrega final | Sistema implantado e documentação do trabalho concluída | 07/12/2026 |

### 3.8 Stakeholders principais

| Stakeholder | Papel | Interesse/Influência |
|---|---|---|
| Direção da empresa de entrega | Patrocinador | Alto |
| Administração / back-office | Usuário principal | Alto |
| Motoristas | Usuários em campo | Alto |
| Companhias aéreas contratantes | Destinatárias da prestação de contas | Alto |
| Passageiro | Beneficiário final | Médio |
| Gerente do projeto | Gestão e desenvolvimento | Alto |
| Faculdade SENAI FATESG | Orientação e avaliação acadêmica | Alto |
| Provedores de serviços externos | Fornecedores de mapas, OCR e nuvem | Médio |

### 3.9 Premissas, restrições e dependências

**Premissas**

- A empresa parceira disponibilizará acesso à operação, a BDOs reais e aos motoristas para entrevistas e testes.
- A empresa parceira disponibilizará um computador ou servidor próprio para hospedar a aplicação durante o teste piloto, dispensando contratação de nuvem.
- Os motoristas possuirão smartphone com câmera e receptor de GPS.
- Os BDOs recebidos seguirão o formato de telex do padrão WorldTracer.
- Haverá conectividade móvel na maior parte das rotas, sendo as interrupções tratadas pelo modo offline.
- Os dados do OpenStreetMap para Goiás e regiões atendidas terão cobertura viária suficiente para o cálculo de distâncias.
- Os valores das praças de pedágio serão informados pela empresa e mantidos por cadastro manual.

**Restrições**

- O projeto deverá ser executado entre 10 de agosto e 7 de dezembro de 2026, dentro do calendário acadêmico.
- Não haverá investimento financeiro inicial: somente softwares de código aberto e recursos gratuitos poderão ser utilizados, ficando vedada a contratação de serviços pagos ou de licenças comerciais.
- A equipe de desenvolvimento é composta por uma única integrante.
- As tecnologias limitam-se ao domínio prévio da desenvolvedora: Java 21, Spring Boot 3, React com TypeScript e PostgreSQL.
- O reconhecimento de caracteres e o cálculo de rotas serão executados em servidor próprio, com desempenho e acurácia inferiores aos de serviços comerciais equivalentes.
- Os dados do OpenStreetMap são licenciados em ODbL, exigindo atribuição visível nos mapas exibidos.
- Não haverá integração eletrônica com os sistemas das companhias aéreas.
- O tratamento dos dados pessoais dos passageiros deverá observar a LGPD.

**Dependências**

- Dados cartográficos do OpenStreetMap (extrato regional) para cálculo de rotas e distâncias.
- Serviço de rotas de código aberto executado localmente (Valhalla ou OSRM).
- Serviço de geocodificação de endereços de código aberto (Nominatim ou Photon).
- Motor de OCR Tesseract instalado no servidor da aplicação.
- Banco de dados PostgreSQL com PostGIS e suporte a Row Level Security.
- Máquina disponibilizada pela empresa parceira para hospedagem durante o piloto.
- Disponibilidade da empresa parceira para a execução do teste piloto.

### 3.10 Riscos iniciais

| Risco | Probabilidade | Impacto | Resposta Inicial |
|---|---|---|---|
| Acurácia do OCR local inferior à de serviços comerciais | Alta | Médio | Pré-tratamento da imagem, treino do Tesseract com amostras do telex e conferência assistida obrigatória |
| Cobertura incompleta do OpenStreetMap em endereços do interior | Média | Médio | Permitir ajuste manual do ponto de entrega e o traçado de rota própria pelo motorista |
| Indisponibilidade da máquina cedida para hospedagem do piloto | Média | Alto | Manter a aplicação em contêineres, com implantação reprodutível em qualquer máquina e backup diário |
| Vazamento de dados entre tenants | Baixa | Alto | Row Level Security e testes automatizados de isolamento em cada incremento |
| Indisponibilidade de conexão durante as rotas | Alta | Médio | Operação offline com sincronização automática |
| Resistência dos motoristas à adoção do aplicativo | Média | Alto | Envolver motoristas desde o levantamento e realizar testes de usabilidade |
| Prazo de dezessete semanas com equipe de um único integrante | Alta | Alto | Desenvolvimento iterativo com priorização do MVP e acompanhamento semanal |
| Desatualização dos valores de pedágio cadastrados manualmente | Média | Baixo | Registrar data de vigência de cada valor e revisá-los a cada fechamento |
| Divergência entre a quilometragem calculada e a percebida pelo motorista | Média | Médio | Trajeto real registrado ao longo da execução, rota própria justificada e justificativa exigida quando o resultado final diverge muito da rota inicialmente sugerida |

### 3.11 Recursos e tecnologias

Em razão da restrição de investimento inicial, toda a pilha tecnológica do projeto piloto é composta por software livre e de código aberto, executado em servidor próprio, sem contratação de serviços pagos ou de licenças comerciais.

- **Equipe:** Uma desenvolvedora full-stack, acumulando a gerência do projeto, com orientação acadêmica da Faculdade SENAI FATESG.
- **Front-end:** React (MIT) com TypeScript (Apache 2.0) e Vite (MIT) no back-office; aplicação web progressiva para o motorista, com service worker gerado por Workbox (MIT), armazenamento local em IndexedDB por meio do Dexie.js (Apache 2.0) e exibição de mapas com Leaflet (BSD) sobre camadas do OpenStreetMap.
- **Back-end:** Java 21 LTS na distribuição Eclipse Temurin (GPLv2 com Classpath Exception), Spring Boot 3, Spring Data JPA, Spring Security com JWT, Flyway Community e Maven, todos sob Apache 2.0.
- **Banco de dados:** PostgreSQL (PostgreSQL License) com a extensão PostGIS (GPLv2) e Row Level Security nativo.
- **OCR:** Tesseract OCR 5 (Apache 2.0), integrado ao back-end pelo Tess4J (Apache 2.0), com pré-processamento das imagens do BDO.
- **Rotas e distâncias:** Motor de rotas de código aberto executado localmente – Valhalla (MIT) ou OSRM (BSD) – sobre extrato regional do OpenStreetMap (ODbL), com geocodificação por Nominatim (GPLv2) ou Photon (Apache 2.0). Os trechos com pedágio são identificados pelo próprio motor de rotas e os valores vêm da tabela de praças cadastrada por tenant.
- **Armazenamento de imagens:** Volume em disco do próprio servidor, com prefixo por tenant e acesso encapsulado por interface de repositório, permitindo migração futura para armazenamento de objetos compatível com S3, como o SeaweedFS (Apache 2.0) ou o Garage (AGPLv3).
- **Relatórios:** Geração de PDF no servidor com Apache PDFBox (Apache 2.0) ou JasperReports Library (LGPLv3).
- **Infraestrutura:** Contêineres Docker Engine (Apache 2.0) ou Podman (Apache 2.0), orquestrados por Compose, com proxy reverso Caddy (Apache 2.0) ou Nginx (BSD) e certificado TLS gratuito emitido pelo Let's Encrypt. Hospedagem em máquina da própria empresa durante o piloto.
- **Testes:** JUnit 5 (EPL 2.0), Mockito (MIT) e Testcontainers (MIT), com documentação da API gerada por Springdoc OpenAPI (Apache 2.0).
- **Ambiente de desenvolvimento:** Todo o back-end será desenvolvido no IntelliJ IDEA, distribuído desde a versão 2025.3 em edição única, com as funcionalidades da antiga Community Edition gratuitas para uso comercial e não comercial e código-fonte publicado sob Apache 2.0. O suporte avançado a Spring pertence à assinatura Ultimate e é dispensável no piloto, podendo ser suprido pela licença acadêmica gratuita da JetBrains ou pelo plugin Spring Explyt (Apache 2.0). O front-end será desenvolvido em VS Code ou VSCodium (MIT).
- **Ferramentas:** Git com repositório em plano gratuito, Penpot (MPL 2.0) para prototipação, draw.io (Apache 2.0) para os diagramas e Bruno ou Hoppscotch (MIT) para testes de API.
- **Licenciamento:** Nenhum componente exige pagamento de licença. Os componentes sob licenças recíprocas (PostGIS, Nominatim, JasperReports) são utilizados como serviços ou bibliotecas separadas, sem incorporação de código ao produto, e os dados do OpenStreetMap são creditados nas telas de mapa conforme exige a ODbL.

### 3.12 Cronograma e orçamento macro

**Duração estimada:** Dezessete semanas, de 10 de agosto a 7 de dezembro de 2026.

**Principais fases**

1. Levantamento de requisitos e modelagem – 4 semanas.
2. Prototipação e preparação do ambiente em contêineres – 2 semanas.
3. Desenvolvimento do MVP – 6 semanas.
4. Motor de tarifas, pedágios e fechamento quinzenal – 2 semanas.
5. Testes e teste piloto em operação real – 2 semanas.
6. Ajustes, implantação e documentação – 1 semana.

**Orçamento estimado:** R$ 0,00. Por se tratar de projeto piloto, não haverá investimento inicial: a solução será construída exclusivamente com software de código aberto e hospedada em máquina já existente na empresa parceira.

**Principais custos**

- Licenças de software: R$ 0,00 – toda a pilha é de código aberto.
- Hospedagem: R$ 0,00 – servidor próprio da empresa parceira, sem contratação de nuvem.
- Reconhecimento de caracteres: R$ 0,00 – Tesseract executado no próprio servidor.
- Rotas, distâncias e geocodificação: R$ 0,00 – motor de rotas local sobre dados do OpenStreetMap.
- Armazenamento de imagens: R$ 0,00 – disco do próprio servidor.
- Domínio e certificado: R$ 0,00 – subdomínio gratuito e certificado Let's Encrypt.
- Energia elétrica e conectividade do servidor: já incorridas pela empresa parceira.

Passam a existir custos apenas na eventual expansão comercial do serviço, fora do escopo deste piloto: servidor em nuvem, domínio próprio, backup externo e, se for o caso, substituição do motor de OCR por serviço comercial de maior acurácia.

### 3.13 Critérios de sucesso

- MVP implantado e disponível até 7 de dezembro de 2026.
- Extração automática correta de, no mínimo, 90% dos campos obrigatórios do BDO em amostra de documentos reais.
- Cem por cento das entregas realizadas no piloto encerradas com comprovante registrado, contendo foto, recebedor, data, hora e geolocalização.
- Relatório quinzenal de pagamento gerado sem ajuste manual e coincidente com a apuração feita em planilha.
- Nenhuma ocorrência de acesso indevido a dados de outro tenant nos testes automatizados de isolamento.
- Redução do tempo de registro de uma ordem de entrega em relação ao processo manual atual.
- Índice de satisfação superior a 80% entre os usuários no teste de aceitação.
- Execução completa do piloto sem qualquer desembolso, mantendo o custo de licenças e de infraestrutura em R$ 0,00.

### 3.14 Governança e autoridade

- **Patrocinador:** Aprovar o projeto, liberar o acesso à operação e aos documentos, autorizar o teste piloto e as mudanças relevantes de escopo.
- **Gerente do Projeto:** Coordenar cronograma, riscos, entregas e a comunicação com os envolvidos.
- **Product Owner / Responsável pelo Produto:** Priorizar funcionalidades e representar as necessidades da operação; papel exercido pela administração da empresa parceira em conjunto com a gerente do projeto.
- **Equipe de Desenvolvimento:** Projetar, desenvolver, testar e documentar a solução.
- **Orientação acadêmica:** Acompanhar o desenvolvimento e avaliar a aderência do trabalho aos requisitos do curso.
- **Aprovação de mudanças de escopo:** Alterações relevantes deverão ser avaliadas pela gerente do projeto e aprovadas pelo patrocinador, com registro em nova versão deste documento.

### 3.15 Aprovação do projeto

A aprovação deste documento representa a autorização formal para o início do projeto, considerando os objetivos, escopo, entregas, premissas, restrições, riscos e demais condições apresentadas neste documento.

- **Patrocinador:** Inácio Barros Brito, Assinatura: ______________________________________
- **Gerente do Projeto:** Marillia Braz Neves Brito, Assinatura: ______________________________________
- **Data:** ____ / ____ / ______

---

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

## 5 Especificação de requisitos

Lista os requisitos funcionais e não funcionais do sistema, seguidos das histórias de usuário (HU) já formuladas a partir deles.

### 5.1 Requisitos funcionais (RF)

| ID | Requisito | Descrição |
|---|---|---|
| RF01 | Capturar imagem do BDO (via de contingência) · **substituído na v1.1 (CR-08)** | Registrar o BDO por fotografia, com extração automática dos campos do padrão WorldTracer por OCR (Tesseract) e tela de conferência obrigatória, na qual o reconhecimento sugere os valores e o operador confirma. A imagem original fica anexada ao registro como prova documental. Via de contingência, usada quando RF21 falhar ou atrasar. |
| RF02 | Autoatribuir a entrega | Permitir que o motorista atribua a si mesmo qualquer BDO disponível no sistema (recém-capturado por fotografia, RF01, ou já recebido automaticamente por e-mail, RF21, e ainda sem motorista responsável). |
| RF03 | Calcular a rota da entrega | Calcular distância, tempo estimado e trechos com pedágio por serviço de rotas de código aberto (Valhalla ou OSRM) sobre dados do OpenStreetMap, permitindo escolher entre rotas alternativas ou traçar rota própria. |
| RF04 | Registrar o trajeto real da viagem | O sistema deve permitir que o motorista recalcule a rota quantas vezes forem necessárias durante a execução da viagem, sem bloqueio prévio. Cada cálculo de rota utilizado fica registrado com data e hora e, junto aos marcos de progresso e às coordenadas do comprovante final ou ocorrência, forma uma sequência de checkpoints que reconstrói o trajeto realmente percorrido. O valor de quilometragem, pedágio e tempo usado como base do pagamento é sempre calculado a partir dessa sequência registrada, nunca de um valor único travado no início da viagem. |
| RF05 | Vincular bagagem carona | Permitir vincular bagagens adicionais a uma entrega principal, remunerando apenas a quilometragem complementar. |
| RF06 | Registrar o comprovante de entrega (POD) | Registrar foto do documento assinado, identificação do recebedor, data, hora e coordenadas geográficas; o ciclo da entrega só se encerra mediante esse registro. |
| RF07 | Registrar ocorrências de entrega | Permitir registrar ocorrências padronizadas quando a entrega não se concretizar, reabrindo o BDO correspondente. |
| RF08 | Configurar tabelas de tarifa | Permitir configurar tarifas por tenant, por motorista e por região, incluindo valores fixos e por quilômetro. |
| RF09 | Gerar o fechamento quinzenal | Emitir relatórios periódicos de pagamento de entregas e de reembolso de pedágios, separadamente e sem ajuste manual. |
| RF10 | Gerenciar empresas assinantes | Permitir o cadastro de empresas assinantes (tenants), planos de assinatura e usuários, com convite ao primeiro administrador do tenant. |
| RF11 | Cadastrar praças de pedágio | Permitir o cadastro das praças de pedágio e de seus valores por tenant, aplicados em ida e volta, com registro da data de vigência. |
| RF12 | Cadastrar e gerenciar planos de assinatura | Permitir cadastrar planos diferenciados por número de motoristas ativos e volume mensal de BDOs, associando cada tenant a um plano. |
| RF13 | Parametrizar configurações por tenant | Permitir que cada tenant configure, de forma independente, tabelas de tarifa, motivos de ocorrência, campos obrigatórios do formulário de baixa, bases aeroportuárias, companhias aéreas atendidas, periodicidade do fechamento e identidade visual dos relatórios. |
| RF14 | Sincronizar dados capturados offline | Sincronizar automaticamente, ao restabelecer a conectividade, os dados capturados offline pela aplicação do motorista (BDOs, rotas, comprovantes e ocorrências). |
| RF15 | Emitir relatórios com identidade visual por tenant | Gerar os relatórios do fechamento periódico (PDF) com a identidade visual configurada por cada tenant. |
| RF16 | Emitir relatório de conferência quinzenal do motorista | Permitir que o motorista visualize, imprima e corrija (com justificativa obrigatória) os dados usados no cálculo do seu pagamento em cada entrega do período. |
| RF21 | Receber o BDO automaticamente por e-mail | Monitorar uma caixa de entrada própria de cada tenant, extrair os campos do BDO a partir do telex do WorldTracer recebido e registrar a entrega automaticamente, sem exigir fotografia nem conferência prévia. Via principal de entrada do BDO; RF01 é a contingência. |

**Nota (2026-09-09):** esta tabela ainda não inclui RF17-RF20 (mensageria, painel de entregas do dia, marcos de progresso, ligação direta ao passageiro; ver `HUs/README.md`), definidos em sessões de trabalho anteriores a esta atualização e fora do pedido desta sessão (que tratou especificamente das seções 1, 2 e do recebimento do BDO). Fica como pendência avaliar se devem ser incluídos aqui.

### 5.2 Requisitos não funcionais (RNF)

| ID | Requisito | Descrição |
|---|---|---|
| RNF01 | Isolar os dados entre tenants | Os dados de um tenant não podem ser acessíveis a outro; isolamento imposto em nível de linha no banco de dados (Row Level Security), verificado por testes automatizados de vazamento a cada incremento. |
| RNF02 | Operar sem conexão | A aplicação do motorista deve operar offline, armazenando dados localmente e sincronizando automaticamente quando a rede for restabelecida. |
| RNF03 | Proteger o acesso e os dados pessoais | Autenticação por token (JWT com claim de tenant), autorização por perfil e tratamento dos dados pessoais do passageiro em conformidade com a LGPD. |
| RNF04 | Ser utilizável em campo pelo motorista | Interface utilizável em smartphone, durante a rota, com o mínimo de toques possível por entrega. |
| RNF05 | Documentar a interface de programação | API documentada em padrão OpenAPI, gerada a partir do código (Springdoc). |
| RNF06 | Manter acurácia mínima de extração do OCR | Extração automática dos campos do BDO com acerto mínimo de 90% em amostra de documentos reais, mitigado por pré-tratamento de imagem e treino do Tesseract. |
| RNF07 | Ser implantável de forma reproduzível | Aplicação implantada em contêineres (Docker/Podman), com ambiente padronizado e reprodutível em qualquer máquina. |
| RNF08 | Operar sem custo de licenciamento | Pilha tecnológica composta exclusivamente por software livre e de código aberto, sem serviços pagos ou licenças comerciais. |
| RNF09 | Exibir atribuição dos dados do OpenStreetMap | Telas com mapas construídos a partir do OpenStreetMap devem exibir atribuição visível, conforme exigido pela licença ODbL. |
| RNF10 | Provisionar novos tenants sem implantação dedicada | O provisionamento de uma nova empresa assinante não exige infraestrutura própria, apenas criação do registro do tenant e convite ao primeiro administrador. |

### 5.3 Histórias de usuário (HU)

Cada HU segue o formato **Como** \<persona\>, **eu quero** \<ação\>, **para que** \<benefício\>, seguido do(s) requisito(s) relacionado(s) e dos critérios de aceite.

**Índice**

| HU | Título | Persona | Requisito(s) |
|---|---|---|---|
| HU01 | Capturar o BDO por fotografia (via de contingência) · **substituída na v1.1 (CR-08)** | Motorista | RF01 |
| HU02 | Autoatribuir a entrega | Motorista | RF02, RF21 |
| HU03 | Calcular e recalcular a rota da entrega | Motorista | RF03 |
| HU04 | Iniciar a viagem e registrar o trajeto real | Motorista | RF04 |
| HU05 | Vincular bagagem carona à entrega | Motorista | RF05 |
| HU06 | Registrar o comprovante de entrega | Motorista | RF06 |
| HU07 | Registrar ocorrência de não entrega | Motorista | RF07 |
| HU08 | Operar offline e sincronizar automaticamente | Motorista | RF14, RNF02 |
| HU17 | Conferir e corrigir meu relatório quinzenal | Motorista | RF16, RN13 |
| HU18 | Trocar mensagens com o passageiro | Motorista | RF17, RD02, RD14, RI12 |
| HU19 | Visualizar o painel de entregas do dia | Motorista | RF18, RD15, RI13, RF21 |
| HU20 | Registrar marcos de progresso da entrega em campo | Motorista | RF19, RD05, RI14 |
| HU21 | Ligar diretamente para o passageiro | Motorista | RF20, RD02, RI15 |
| HU09 | Configurar tabelas de tarifa | Administrador do tenant | RF08 |
| HU10 | Cadastrar praças de pedágio | Administrador do tenant | RF11 |
| HU11 | Parametrizar configurações do tenant | Administrador do tenant | RF13 |
| HU12 | Gerar o fechamento quinzenal | Administrador do tenant | RF09 |
| HU13 | Emitir relatórios com identidade visual do tenant | Administrador do tenant | RF15 |
| HU14 | Cadastrar empresa assinante (tenant) | Administrador da plataforma | RF10 |
| HU15 | Convidar o primeiro administrador do tenant | Administrador da plataforma | RF10 |
| HU16 | Gerenciar planos de assinatura | Administrador da plataforma | RF12 |

#### 5.3.1 Motorista

**HU01: Capturar o BDO por fotografia (via de contingência)**

> **Substituída em 21/11/2026 (CR-08).** A captura do BDO por fotografia foi removida do sistema. O BDO entra pelo e-mail (RF21) ou é incluído pela empresa no painel, colando o telex do WorldTracer ou digitando (API PR #32, app PR #46, migração V49). Os BDOs capturados antes ficam no histórico. Registro da mudança: `Gestão de configuração e mudanças/solicitacoes-de-mudanca.md`, fora deste repositório.

**Como** motorista, **eu quero** fotografar o BDO recebido da companhia aérea quando ele não tiver chegado automaticamente no sistema, **para que** eu não fique parado em campo esperando uma falha do recebimento automático (RF21) ser corrigida.

*Requisito(s) relacionado(s):* RF01

*Critérios de aceite:*
- Devo poder fotografar um BDO a qualquer momento, mesmo sem saber se ele já chegou automaticamente por e-mail (RF21).
- Ao fotografar o BDO, o sistema deve extrair automaticamente os campos do padrão WorldTracer por OCR.
- Antes de confirmar o registro, devo ver uma tela de conferência com os valores sugeridos pelo OCR, podendo corrigi-los (RI01, RN01): conferência exclusiva desta via; o BDO recebido automaticamente (RF21) não passa por ela.
- A imagem original do BDO deve ficar anexada ao registro como prova documental (RD02).
- O registro só é salvo após minha confirmação explícita na tela de conferência.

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
- A entrega só muda para o estado "encerrada com sucesso" após esse registro completo (RN04, RD05).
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
- O sistema deve registrar automaticamente, na mesma conversa, notificações de mudança de status da entrega (ex.: "saiu para entrega"), sem que eu precise digitá-las (RF17).
- Se a entrega não tiver e-mail do passageiro capturado no BDO, devo ver esse aviso claramente, sem uma conversa "vazia" que pareça um erro — sem e-mail não há como convidar o passageiro ao Telegram (RD02).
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
- Durante a execução de uma entrega, devo poder registrar os marcos "a caminho do endereço" e "chegada no endereço", cada um com uma ação de um toque (RI02, RI14).
- Registrar esses marcos não pode ser pré-condição para registrar o comprovante de entrega (HU06) ou uma ocorrência (HU07); devo poder pular direto para o desfecho a qualquer momento.
- Cada marco registrado deve disparar automaticamente uma notificação ao passageiro na mesma conversa da entrega (HU18, RF17), quando houver contato disponível (RD02).
- O marco mais recente de cada entrega deve ficar visível no painel de entregas do dia (HU19).

**HU21: Ligar diretamente para o passageiro**

**Como** motorista, **eu quero** ligar diretamente para o passageiro a partir da tela da entrega, **para que** eu resolva rapidamente uma dúvida ou imprevisto sem precisar sair do app para buscar o número em outro lugar.

*Requisito(s) relacionado(s):* RF20, RD02, RI15

*Critérios de aceite:*
- Na tela da entrega, devo ver uma opção de ligação direta para o passageiro, usando o telefone capturado no BDO (RD02).
- Ao acionar essa opção, o sistema deve iniciar a chamada telefônica pelo próprio dispositivo (ex.: link `tel:`), sem exigir que eu digite ou copie o número manualmente.
- Essa opção deve estar disponível no mesmo local onde vejo a conversa por mensagens da entrega (HU18).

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

## 6 Diagramas de classe

Diagramas de classes das principais entidades do sistema relacionadas ao domínio do sistema.

**Figura 1: Diagrama de classes do domínio Milebag**

![Diagrama de classes do domínio Milebag](imagens/diagrama-classes.png)

**Regenerado em 2026-09-09** para refletir a evolução dos requisitos até essa data (ver `sessao/2026-09-09.md`), principalmente a substituição do modelo de rota congelada por um trajeto reconstruído durante a execução, e a adição da mensageria motorista-passageiro. Fonte editável mantida em `imagens/diagrama-classes.mmd` (sintaxe Mermaid), para não depender de engenharia reversa de uma imagem na próxima atualização.

O diagrama segue a notação UML e cobre os três agrupamentos do domínio do sistema:

- **Acesso e multi-tenancy:** `Tenant`, `PlanoAssinatura` e `ConviteAdministrador`, e a hierarquia de usuários (`Usuario`, abstrata, especializada em `Motorista`, `AdministradorTenant` e `AdministradorPlataforma` por herança), refletindo o isolamento por tenant (RNF01) e o convite ao primeiro administrador (RF10).
- **Operação da entrega:** `Bdo`, `Entrega`, `BagagemCarona`, `Trajeto` (histórico reconstruído da viagem, composto por `CalculoRota` e `CheckpointGps`, RF03/RF04, substitui a antiga `Viagem`/snapshot congelado), `AjusteViagem` (correção aditiva do motorista, RF16), `ComprovanteEntrega` (POD, RF06), `Ocorrencia`, `MotivoOcorrencia` (RF07) e `Mensagem` (conversa motorista-passageiro por Telegram/e-mail, RF17/RD14).
- **Financeiro:** `TabelaTarifa` (RF08), `PracaPedagio`/`PracaPedagioValor` (RF11) e `Fechamento`/`ItemFechamento` (RF09).

As multiplicidades registram as regras de negócio centrais do domínio: uma `Entrega` possui no máximo um `Trajeto` (composição) e no máximo um `ComprovanteEntrega`; um `Trajeto` acumula um ou mais `CalculoRota` (o motorista pode recalcular a rota livremente durante a execução, RN02) e zero ou mais `CheckpointGps` (marcos de progresso e comprovante/ocorrência), consolidados em quilometragem final apenas no encerramento, sem que nenhum registro individual seja sobrescrito; um `Bdo` origina no máximo uma `Entrega` ou uma `BagagemCarona`; cada `PracaPedagio` mantém o histórico de valores vigentes em `PracaPedagioValor` (composição); cada `Fechamento` consolida vários `ItemFechamento`, um por entrega do motorista no período; e uma `Entrega` acumula zero ou mais `Mensagem`, nunca reescritas (RD14).

## 7 Ambiente de produção

Esta seção define os requisitos mínimos de hardware, software, infraestrutura e serviços necessários para a execução do sistema no ambiente do teste piloto, conforme estabelecido nas seções 3.9 (Premissas, restrições e dependências) e 3.11 (Recursos e tecnologias) deste documento.

### 7.1 Hardware

**Servidor**

O sistema será hospedado em máquina própria da empresa parceira, disponibilizada para o piloto sem contratação de nuvem, conforme premissa registrada na seção 3.9. O dimensionamento de processador, memória RAM e armazenamento dessa máquina ainda não foi definido e depende de avaliação técnica da capacidade do equipamento cedido frente à carga esperada no piloto (número de tenants, volume de BDOs processados e uso simultâneo dos serviços de banco de dados, OCR e rotas listados na seção 7.2). Essa avaliação fica registrada como pendência a ser resolvida antes da implantação, em linha com o risco de indisponibilidade da máquina cedida já identificado na seção 3.10.

**Dispositivos cliente**

- Motorista: smartphone com câmera e receptor de GPS, conforme premissa da seção 3.9, necessário para a captura fotográfica do BDO (RF01), o registro de checkpoints do trajeto (RF04) e o comprovante de entrega com geolocalização (RF06).
- Administração e back-office: computador com navegador web atualizado, suficiente para acessar a aplicação em React descrita na seção 2.5.

Não há, até o momento, versões mínimas de sistema operacional ou de navegador definidas para nenhum dos dois perfis de dispositivo.

### 7.2 Software

Componentes de software que precisam estar disponíveis no servidor de produção, todos já relacionados nas seções 2.5 e 3.11:

| Componente | Função no ambiente de produção |
|---|---|
| Java 21 LTS (Eclipse Temurin) | Runtime da aplicação back-end (Spring Boot 3) |
| PostgreSQL com extensão PostGIS | Banco de dados relacional e geográfico, com Row Level Security ativado para isolamento entre tenants (RNF01) |
| Tesseract OCR 5 com Tess4J | Extração automática dos campos do BDO (RF01, RNF06) |
| Valhalla ou OSRM | Motor de cálculo de rota, distância e pedágios (RF03, RF04) |
| Nominatim ou Photon | Geocodificação de endereços |
| Apache PDFBox ou JasperReports Library | Geração dos relatórios do fechamento quinzenal (RF09, RF15) |

No lado cliente, a aplicação do motorista depende de navegador com suporte a instalação de aplicação web progressiva (PWA), service worker (Workbox) e armazenamento local via IndexedDB (Dexie.js), necessários para a operação offline (RNF02).

### 7.3 Infraestrutura

- Contêineres Docker Engine ou Podman, orquestrados por Compose, garantindo ambiente padronizado e implantação reprodutível (RNF07).
- Proxy reverso Caddy ou Nginx, responsável por expor a aplicação e encaminhar as requisições aos contêineres internos.
- Certificado TLS emitido pelo Let's Encrypt, sem custo, para tráfego criptografado.
- Volume em disco do próprio servidor para armazenamento das imagens de BDO e dos comprovantes de entrega, segmentado por prefixo de tenant, com acesso encapsulado em repositório que permite migração futura para armazenamento de objetos compatível com S3.
- Rotina de backup diário da máquina, conforme mitigação definida na seção 3.10 para o risco de indisponibilidade do servidor.
- Conectividade de rede móvel disponível na maior parte das rotas dos motoristas, com as interrupções absorvidas pelo modo de operação offline (RNF02), conforme premissa da seção 3.9.

### 7.4 Serviços externos necessários

- Extrato regional dos dados cartográficos do OpenStreetMap, cobrindo Goiás e as regiões atendidas, para o cálculo de rotas e distâncias.
- Caixa de entrada de e-mail própria de cada tenant, monitorada pelo sistema para o recebimento automático do BDO (RF21).
- Emissão de certificado TLS pelo Let's Encrypt.

Esses componentes são executados localmente ou consumidos como dados abertos, sem contratação de serviço pago, em conformidade com a restrição de orçamento zero definida na seção 3.9 e no orçamento macro da seção 3.12.

## 8 Especificação de interface

Esta seção apresenta os protótipos de interface das principais telas do sistema, evoluindo de wireframes (baixa fidelidade) para mockups (alta fidelidade) com prototipação interativa, a partir das regras de interface RI01 a RI15 (`requisitos/05-regras-interface.md`) e do protótipo funcional em React já em desenvolvimento (`mile_bag_prototipo/src/pages/motorista`, seção 2.5).

### 8.1 Ferramenta e metodologia

Os protótipos desta seção foram desenvolvidos no Figma, ferramenta definida pelo professor orientador para esta etapa do trabalho. Cabe registrar que a seção 3.11 deste documento define o Penpot como ferramenta de prototipação, por ser software de código aberto compatível com a restrição de orçamento zero da seção 3.9; o uso do Figma nesta seção é uma exceção pontual a essa decisão, e a inconsistência entre as duas seções fica registrada aqui para avaliação da orientação, sem alteração retroativa da decisão já aprovada na seção 3.11.

O processo seguiu duas etapas, ambas no Figma. Primeiro, a estrutura da interface foi definida em wireframes, sem cor ou tipografia, apenas organizando elementos, hierarquia da informação e fluxo de navegação (seção 8.3). Em seguida, cada tela evoluiu para um mockup de alta fidelidade (seção 8.4), aplicando a paleta de cores e a tipografia já em uso no protótipo funcional em React (Tailwind CSS: tons de azul para ações primárias, cinza para textos e bordas, verde para confirmação, vermelho para ocorrências e âmbar para avisos), finalizado com prototipação interativa que liga as cinco telas por conexões de clique, simulando a navegação real do aplicativo do motorista.

Antes de finalizar os mockups, as cinco telas (e as páginas correspondentes do protótipo funcional em React) foram revisadas contra o documento de diretrizes de usabilidade e acessibilidade do projeto (`evidencias/ihc-diretrizes.md`, baseado nas heurísticas de Nielsen, na ISO 9241 e na WCAG 2.1 nível AA). A revisão identificou três problemas de alta severidade, corrigidos tanto no código do protótipo quanto nos mockups: identificadores internos de requisitos e histórias (ex.: "HU06", "RF21", "FR-004") apareciam em textos visíveis ao motorista, o que expõe vocabulário de implementação ao usuário final; textos de apoio usavam um tom de cinza claro demais (`slate-400`, contraste aproximado de 2,9:1, abaixo do mínimo de 4,5:1 exigido); e vários botões de ação tinham altura de toque abaixo dos 44×44 px mínimos recomendados para uso em campo com uma mão. Os mockups desta seção já refletem essas correções.

Além dessas correções, todas as cinco telas receberam uma barra de acessibilidade fixa, logo abaixo da barra de status, com três controles: diminuir o tamanho da fonte ("A−"), aumentar o tamanho da fonte ("A+") e alternar o modo de alto contraste ("Alto contraste"). Os três controles têm 44 px de altura, seguem o mesmo alvo de toque mínimo aplicado ao restante da interface, e aparecem na mesma posição em todas as telas, reforçando a consistência de navegação (seção 5 do `ihc-diretrizes.md`) e atendendo ao requisito de zoom e ajuste de contraste da WCAG 2.1 nível AA.

### 8.2 Telas selecionadas

Foram priorizadas as cinco telas que concentram o núcleo do fluxo do motorista, da atribuição da entrega ao fechamento financeiro:

| Tela | Persona | HU / RF relacionados | RI relacionadas |
|---|---|---|---|
| Painel de entregas do dia | Motorista | HU19, HU02, RF02, RF21 | RI13 |
| Conferência do BDO por OCR | Motorista | HU01, RF01 | RI01 |
| Tela da entrega em execução (rota, marcos, conversa e ligação) | Motorista | HU03, HU04, HU18, HU20, HU21, RF03, RF04, RF17, RF19, RF20 | RI03, RI12, RI14, RI15 |
| Comprovante de entrega (POD) | Motorista | HU06, RF06 | RI02 |
| Relatório quinzenal | Motorista | HU17, RF16 | RI11 |

### 8.3 Wireframes (baixa fidelidade)

Os wireframes representam apenas a estrutura das telas (organização dos elementos, hierarquia da informação e fluxo de navegação), sem tratamento visual.

**Figura 2: Wireframe - Painel de entregas do dia**

![Wireframe - Painel de entregas do dia](imagens/wireframe-01-painel-entregas.png)

**Figura 3: Wireframe - Conferência do BDO por OCR**

![Wireframe - Conferência do BDO por OCR](imagens/wireframe-02-conferencia-bdo.png)

**Figura 4: Wireframe - Tela da entrega em execução**

![Wireframe - Tela da entrega em execução](imagens/wireframe-03-tela-entrega.png)

**Figura 5: Wireframe - Comprovante de entrega**

![Wireframe - Comprovante de entrega](imagens/wireframe-04-comprovante-entrega.png)

**Figura 6: Wireframe - Relatório quinzenal**

![Wireframe - Relatório quinzenal](imagens/wireframe-05-relatorio-quinzenal.png)

### 8.4 Mockups (alta fidelidade) e prototipação interativa

Os mockups aplicam a identidade visual já em uso no protótipo funcional (seção 2.5) e já incorporam as correções de usabilidade e acessibilidade e a barra de acessibilidade descritas na seção 8.1. Cada tela foi construída dentro de uma moldura de smartphone, reproduzindo a interface real do aplicativo do motorista.

**Figura 7: Mockup - Painel de entregas do dia**

![Mockup - Painel de entregas do dia](imagens/mockup-01-painel-entregas.png)

**Figura 8: Mockup - Conferência do BDO por OCR**

![Mockup - Conferência do BDO por OCR](imagens/mockup-02-conferencia-bdo.png)

**Figura 9: Mockup - Tela da entrega em execução**

![Mockup - Tela da entrega em execução](imagens/mockup-03-tela-entrega.png)

**Figura 10: Mockup - Comprovante de entrega**

![Mockup - Comprovante de entrega](imagens/mockup-04-comprovante-entrega.png)

**Figura 11: Mockup - Relatório quinzenal**

![Mockup - Relatório quinzenal](imagens/mockup-05-relatorio-quinzenal.png)

A prototipação interativa liga as cinco telas simulando o fluxo real do motorista: da atribuição de um BDO no painel, passando pela captura e conferência do documento, pela execução da entrega com registro de marcos, até o comprovante de entrega e a conferência do relatório quinzenal. As ligações implementadas (clique, navegar) são:

| Origem | Elemento | Destino |
|---|---|---|
| Painel de entregas | Botão "+ Capturar BDO" | Conferência do BDO por OCR |
| Painel de entregas | Cartão "BDO GYN-40213" | Tela da entrega em execução |
| Conferência do BDO por OCR | Link "← Minhas entregas" | Painel de entregas |
| Conferência do BDO por OCR | Botão "Confirmar BDO" | Painel de entregas |
| Tela da entrega em execução | Link "← Painel de entregas" | Painel de entregas |
| Tela da entrega em execução | Botão "Registrar comprovante de entrega" | Comprovante de entrega |
| Comprovante de entrega | Link "← BDO GYN-40213" | Tela da entrega em execução |
| Comprovante de entrega | Botão "Confirmar comprovante e encerrar entrega" | Painel de entregas |
| Relatório quinzenal | Link "← Painel de entregas" | Painel de entregas |

O arquivo completo, com as páginas "Wireframes" e "Mockups" e as nove conexões de prototipação acima já configuradas (modo Prototype), está disponível em: https://www.figma.com/design/fVZjHajwTr3xSiBf0PRRYC

## 9 Descrição do desenvolvimento do sistema proposto

Descreve, através da apresentação de telas, o desenvolvimento do sistema proposto.

## 10 Considerações finais

Insere as considerações finais e proposta de trabalhos futuros.

## Referências

Utilizada para indicar ao leitor as fontes consultadas para a elaboração do trabalho. São referenciados todos os tipos de materiais, como livros, revistas, folhetos, relatórios, documentos da internet, mapas, manuscritos entre outros.

As referências devem estar em ordem alfabética com alinhamento à esquerda e com espaçamento simples.

Devem ser utilizados os padrões estabelecidos pela ABNT.

---

## Apêndice A – Título do apêndice (opcional)

Documento a parte do texto, mas que o complementa e agrega valor ao trabalho produzido. Esse documento deve ser produzido pelo mesmo autor ou autores do trabalho apresentado.

## Anexo A – Título do anexo (opcional)

Documento a parte do texto, mas que o complementa e agrega valor ao trabalho produzido. Esse documento NÃO DEVE ser produzido pelo mesmo autor ou autores do trabalho apresentado. Trata-se de um documento ou parte de um documento produzido por outro autor, que foi anexado ao trabalho com o objetivo de enriquecer o conteúdo apresentado.

NÃO ESQUECER DE REFERENCIAR DEVIDAMENTE O DOCUMENTO ANEXADO.
