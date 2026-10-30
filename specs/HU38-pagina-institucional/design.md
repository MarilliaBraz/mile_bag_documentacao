# Desenho: HU38 — Página institucional e pedido de demonstração

**Data:** 2026-10-30
**Situação:** aguardando aprovação da usuária

## Intenção

O Milebag ainda não tem clientes nem presença pública. Quem chega ao endereço do sistema hoje cai direto no login do motorista. A HU38 cria uma página de apresentação no endereço principal (`/`) para **empresas de entrega de bagagens** e **companhias aéreas**. A página explica o que o sistema faz e leva o visitante a **pedir uma demonstração**, pelo formulário ou pelo WhatsApp.

Junto com a página, sai um **plano de divulgação**, começando do zero: o que publicar, onde e com que frequência, para que esses clientes cheguem até a página.

## Objetivos

- Explicar, em poucos minutos de leitura, o que o Milebag faz para cada um dos dois públicos e como as duas pontas se ligam (a companhia encaminha a bagagem encontrada, e a parceira entrega).
- Gerar pedidos de demonstração. O formulário envia o pedido por e-mail para **marillia.dev@gmail.com**, e o botão de WhatsApp abre a conversa com **(62) 98105-7152**.
- Manter "Entrar" sempre visível no topo para quem já é cliente.
- Ter um plano de divulgação prático para os primeiros meses.

## Fora do escopo

- Preços e planos: ficam para a demonstração.
- Blog, área de conteúdo, captação automática, CRM, newsletter e pixel de anúncios.
- Cadastro de empresa pela própria página: o cadastro continua sendo feito pela plataforma (HU14).

## O que seria um fracasso, mesmo funcionando

- Prometer o que não existe: números de clientes, depoimentos, logos de companhias ou "mais de X entregas". **Não há clientes ainda**, então a página fala só do que o sistema faz.
- Telas do app com dados reais de passageiros.
- Animação que atrapalha a leitura, pesa no celular ou ignora quem pede menos movimento.
- Mudar o que o motorista vê: o app instalado (PWA, `start_url: /motorista`) continua abrindo no painel.
- Formulário que vira porta de spam para a caixa de e-mail.

## Decisões da usuária

- **Públicos:** empresas de entrega de bagagens e companhias aéreas.
- **Ação esperada:** pedir demonstração por formulário e por WhatsApp.
- **Destino do formulário:** e-mail para marillia.dev@gmail.com.
- **WhatsApp:** (62) 98105-7152, ou seja, `https://wa.me/5562981057152`.
- **Visual:** opção **A, "A jornada da mala"**. Fundo azul-marinho e uma linha animada que leva a mala da esteira do aeroporto até a porta do passageiro, avançando com a rolagem.
- **Prova social:** nenhuma; só o que o sistema faz.
- **Preços:** fora da página.
- **"Entrar":** visível no topo da página, num cabeçalho fixo.
- **Divulgação:** começa do zero (sem redes, site ou lista).
- **Onde fica:** dentro do app, no ar junto com o sistema em **https://www.milebag.com.br**. É esse o endereço que a divulgação usa.

## A página

Ordem das seções, com a linha da mala atravessando a página de cima a baixo:

1. **Cabeçalho fixo:** marca Milebag, "Entrar" (leva a `/login`), "Pedir demonstração" (rola até o formulário) e a troca de idioma.
2. **Topo:** "Da esteira do aeroporto à porta do passageiro." Um subtítulo diz o que é o sistema, com os botões "Pedir demonstração" e WhatsApp. A mala parte do aeroporto.
3. **O problema:** cartões curtos com as dores dos dois lados. A bagagem encontrada fica parada; o BDO chega em papel ou e-mail; o passageiro fica sem notícia; o fechamento com os motoristas é feito na mão.
4. **A jornada:** paradas na linha, cada uma com uma tela real do app:
   - a companhia registra a mala pela foto da etiqueta (HU34/35);
   - encaminha para a empresa parceira (HU37);
   - o motorista recebe o aviso, assume e segue a rota (HU32, HU02, HU03);
   - o passageiro acompanha no mapa (HU31);
   - o motorista registra o comprovante (HU06);
   - a empresa faz o fechamento quinzenal (HU12).
5. **Para quem:** "Empresa de entrega" e "Companhia aérea", lado a lado no computador e em abas no celular, com os recursos de cada uma.
6. **Diferenciais:** funciona offline (HU08), dados isolados por empresa, relatórios com a marca do cliente (HU13), pt/es/en e acessibilidade (texto, contraste e tema).
7. **Como começar:** pedir a demonstração → conversa com apresentação e planos → cadastro da empresa e convite da equipe.
8. **Pedir demonstração:** formulário e botão de WhatsApp. A mala chega à porta, com o selo "Entregue".
9. **Rodapé:** "Entrar", idiomas, contato e o aviso de uso dos dados do formulário (LGPD).

### Formulário

- **Campos:** nome, empresa, perfil (empresa de entrega ou companhia aérea), e-mail, telefone/WhatsApp (opcional), mensagem (opcional) e consentimento ("Autorizo o contato sobre a demonstração").
- **Depois de enviar:** mensagem de confirmação na própria página e oferta do WhatsApp para falar na hora. Em caso de falha, um texto legível com o WhatsApp como alternativa.

## Como vai ser feito

### App (`mile_bag_app`)

- **Rota:** nova rota pública `/` com a página. Quem já está logado é levado à sua área, pela mesma regra que o login já usa. A rota curinga (`*`) continua como está.
- **Estrutura:** a página segue a organização do app, em `src/features/institucional/`, com os textos em pt/es/en no i18n existente.
- **Animações:** com CSS e a biblioteca **Motion** (`motion/react`). A linha da mala acompanha a rolagem, e as seções e ícones aparecem ao entrar na tela. Com `prefers-reduced-motion`, tudo fica parado e legível.
- **Telas do app:** capturas da homologação com dados de teste (nomes fictícios). Arquivos otimizados (WebP), com texto alternativo.
- **Desempenho:** a página é carregada à parte (lazy), para não pesar o app do motorista. As imagens carregam sob demanda.
- **Busca e compartilhamento:** título, descrição e Open Graph no `index.html`, com URL e imagem absolutas em `https://www.milebag.com.br`, para a página aparecer bem em buscas e na prévia de links no WhatsApp e no LinkedIn. Também entram `robots.txt` e `sitemap.xml`, com só `/` indexável; as áreas logadas ficam fora da busca.

### API (`mile_bag_api`)

- **Endpoint:** `POST /api/v1/publico/demonstracao`, público (`permitAll`), com validação dos campos.
- **Envio:** e-mail para o endereço da configuração `milebag.demonstracao.destino` (padrão `marillia.dev@gmail.com`), pelo `EmailSender` existente, com `Reply-To` do interessado.
- **Antispam:**
  - campo-isca invisível (honeypot);
  - tempo mínimo de preenchimento;
  - limite por IP, em memória, no mesmo padrão do `LimitadorTentativasLogin`.
- **Sem banco:** os pedidos não são gravados. O registro é o e-mail.
- **Envio de e-mail:** usa o SMTP já configurado em cada ambiente (`MILEBAG_SMTP_*`). Hoje o envio está desligado na homologação. Para o teste real, o `.env` da homologação recebe uma conta remetente. Sem SMTP, o endpoint responde erro, e a página explica e oferece o WhatsApp. Nada se perde em silêncio.

### Documentação (`mile_bag_documentacao`)

- HU38, RF31 (página institucional e pedido de demonstração), RI25 (regras da página) e `specs/HU38-pagina-institucional/` (spec, plano, contrato e tarefas), como nas HUs anteriores.
- O plano de divulgação fica em `marketing/plano-divulgacao.md`.

### Plano de divulgação (com a skill de marketing)

Partindo do zero, para os dois públicos (B2B, poucas e grandes contas):

- **Posicionamento e mensagens** por público.
- **Canais:** LinkedIn (perfil da empresa e perfil pessoal da fundadora), WhatsApp Business e Google (perfil da empresa e busca).
- **Calendário dos primeiros 90 dias:** com temas e formatos (vídeo curto da "jornada da mala", carrossel por dor, bastidores do produto), sem prometer resultados.
- **Prospecção direta:** lista de empresas de entrega e companhias atendidas nos aeroportos de interesse, e textos de primeira abordagem por e-mail, LinkedIn e WhatsApp.
- **O que medir:** visitas à página, cliques no WhatsApp e pedidos de demonstração.

## Decisões do construtor

- Textos finais da página, ícones, ilustração da mala e da linha, e o ritmo das animações, dentro do visual A e das cores do app (azul #2563eb, amarelo #ffc21a e azul-marinho #0b1530).
- Limites do antispam (sugestão: 5 pedidos por IP por hora).
- Quais telas do app usar em cada parada da jornada.
- O e-mail marillia.dev@gmail.com não aparece na página. O contato público é o formulário e o WhatsApp, para não expor o endereço a spam.
- Na divulgação, o perfil pessoal no LinkedIn é sugestão; a usuária decide se usa.

## Validação

- Na homologação: página no ar em `/`, com:
  - "Entrar" visível o tempo todo;
  - uso no celular e no computador;
  - os três idiomas;
  - movimento reduzido;
  - formulário enviando o e-mail de verdade para marillia.dev@gmail.com (só nos testes da usuária);
  - antispam recusando o envio automático;
  - WhatsApp abrindo a conversa;
  - usuário logado redirecionado;
  - app do motorista sem mudança.
- Lighthouse: desempenho, acessibilidade e SEO.
