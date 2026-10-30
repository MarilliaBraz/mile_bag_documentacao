# HU38 — Página institucional e pedido de demonstração: plano de implementação

> **Para quem executa:** seguir tarefa a tarefa (superpowers:executing-plans). Os passos usam caixas (`- [ ]`) para acompanhar.

**Objetivo:** página pública em `/` que apresenta o Milebag a empresas de entrega e companhias aéreas e recebe pedidos de demonstração por formulário (e-mail) e WhatsApp, mais o plano de divulgação.

**Arquitetura:**
- **API:** endpoint público `POST /api/v1/publico/demonstracao`, sem banco. Valida, aplica o antispam e envia o e-mail pelo `EmailSender`.
- **App:** feature nova `institucional`, carregada sob demanda (lazy) na rota `/`, com animações em Motion e textos pt/es/en no i18n existente.
- **Documentação:** HU, requisitos, spec e o plano de divulgação.

**Stack:**
- Spring Boot e JUnit 5 com Mockito (API);
- React 19, react-router 7, Vite 8, TypeScript 6 e `motion` (app);
- Playwright (`playwright-core`) no teste ponta a ponta.

**Desenho aprovado:** `specs/HU38-pagina-institucional/design.md`.

## Restrições globais

- **Endereço público:** `https://www.milebag.com.br`. **WhatsApp:** `https://wa.me/5562981057152`. **Destino do formulário:** `marillia.dev@gmail.com`, que nunca aparece na página.
- **Proibido inventar:** nenhum número de clientes, depoimento, logo de companhia ou métrica. Só o que o sistema faz.
- **Sem preços** na página.
- **"Entrar"** fica no cabeçalho fixo e visível em qualquer rolagem, de 360 px de largura para cima.
- **Movimento:** com `prefers-reduced-motion: reduce`, nenhuma animação, e todo o conteúdo visível.
- **App do motorista:** `start_url` continua `/motorista`, e as rotas existentes não mudam.
- **Telas do app** usadas como imagem só com dados de teste da homologação.
- **Commits:** Conventional Commits, sem atribuição de IA. Branch `feature/HU38-pagina-institucional` em cada repositório, saindo da `main`.
- **Textos:**
  - mensagens da API sem acento, como as demais;
  - o texto do e-mail com acento (segue `AvisoPassageiroEncaminhamento`);
  - textos da página em pt, es e en.

## Pontos de atenção na revisão

1. **SMTP desligado:** `EmailSenderSmtp` só registra um aviso, sem lançar erro. O serviço precisa responder **503**, e a página mostra o erro com o WhatsApp, nunca "enviado". Coberto pelo `DemonstracaoServiceTest#smtpDesligadoResponde503` e pelo e2e, porque a homologação está com SMTP desligado.
2. **Usuário logado** que abre `/` vai para `rotaInicialDo(papel)`, sem ver a página. Coberto pelo e2e (`logado vai para a área`).
3. **Movimento reduzido:** seções e paradas visíveis (opacidade 1) sem rolar. Coberto pelo e2e (`movimento reduzido`).
4. **Celular de 360 px:** sem rolagem horizontal, com "Entrar" e "Pedir demonstração" visíveis no topo depois de rolar até o rodapé. Coberto pelo e2e (`celular 360`).
5. **Envio duplo e limite:** o botão fica desabilitado durante o envio, e o 6º pedido do mesmo IP na hora recebe **429** com mensagem legível. Coberto pelo `LimitadorPedidosDemonstracaoTest` e pelo e2e (`limite`).

---

## T001 — Documentação da HU38

**Arquivos (`mile_bag_documentacao`):**
- Criar `HUs/institucional/HU38-pagina-institucional.md` (formato das HUs anteriores: "Como / quero / para que", requisitos e critérios de aceite).
- Alterar `HUs/README.md` (linha da HU38 no índice).
- Alterar `requisitos/01-requisitos-funcionais.md` (RF31: página institucional e pedido de demonstração), `requisitos/05-regras-interface.md` (RI25: seções, "Entrar" fixo, movimento reduzido, idiomas) e, só se existir arquivo de RNF de segurança, o antispam.
- Criar `specs/HU38-pagina-institucional/spec.md` (histórias e critérios no formato da HU37), `contracts/demonstracao-api.md` (contrato da T002) e `tasks.md` (T001–T010).

- [ ] Escrever os arquivos a partir do `design.md` e deste plano.
- [ ] Commit `docs(HU38): pagina institucional e pedido de demonstracao (RF31, RI25)`, incluindo `design.md` e `plan.md`.

## T002 — API: pedido de demonstração

**Arquivos (`mile_bag_api`):**
- Criar `business/demonstracao/controller/DemonstracaoController.java`, `model/PedidoDemonstracaoRequest.java`, `model/PerfilCliente.java`, `service/DemonstracaoService.java` e `service/LimitadorPedidosDemonstracao.java`.
- Criar `core/config/DemonstracaoProperties.java` e `core/exception/EnvioIndisponivelException.java` e `LimiteDemonstracaoException.java`.
- Alterar `core/config/security/SecurityConfig.java` (`permitAll` para `POST /api/v1/publico/demonstracao`, com comentário da HU38 no estilo dos outros), `core/exception/GlobalExceptionHandler.java` e `src/main/resources/application.yml` (`milebag.demonstracao.destino: ${MILEBAG_DEMONSTRACAO_DESTINO:marillia.dev@gmail.com}`).
- Testes: `src/test/.../demonstracao/service/DemonstracaoServiceTest.java` e `LimitadorPedidosDemonstracaoTest.java`.

**Interfaces:**
- `enum PerfilCliente { EMPRESA_ENTREGA, COMPANHIA_AEREA }`.
- `record PedidoDemonstracaoRequest(String nome, String empresa, PerfilCliente perfil, String email, String telefone, String mensagem, Boolean consentimento, String site, Long preenchidoEmMs)`. `site` é o campo-isca; `preenchidoEmMs` é o tempo entre abrir e enviar o formulário.
- `record DemonstracaoProperties(String destino)` com `@ConfigurationProperties("milebag.demonstracao")`, registrado como `ConviteProperties`.
- `DemonstracaoService#pedir(PedidoDemonstracaoRequest pedido, String ip): void`.
- `LimitadorPedidosDemonstracao#registrar(String ip): void` lança `LimiteDemonstracaoException`. `MAXIMO = 5` por `JANELA = Duration.ofHours(1)`, em memória (`ConcurrentHashMap`), no padrão do `LimitadorTentativasLogin`, com o mesmo comentário sobre instância única.
- **Erros:**
  - `LimiteDemonstracaoException` → 429, tipo `limite-demonstracao`, "Muitos pedidos. Tente novamente mais tarde ou fale pelo WhatsApp.";
  - `EnvioIndisponivelException` → 503, tipo `envio-indisponivel`, "Nao foi possivel enviar o pedido agora. Fale conosco pelo WhatsApp.".
- **Controller:** `@PostMapping("/api/v1/publico/demonstracao") @ResponseStatus(NO_CONTENT)`. O IP vem do primeiro valor de `X-Forwarded-For` ou, sem ele, de `request.getRemoteAddr()`.

**Regras do `pedir`, nesta ordem:**
1. `site` preenchido ou `preenchidoEmMs < 3000`: retorna sem enviar e sem erro (o robô recebe 204).
2. Validação, com `RegraNegocioException` → 400:
   - `nome` 2–100 caracteres;
   - `empresa` 2–120;
   - `perfil` obrigatório;
   - `email` válido, até 254;
   - `telefone` opcional, até 30, só `[0-9+()\- ]`;
   - `mensagem` opcional, até 2000;
   - `consentimento == true`.
   Os textos são aparados (`trim`) antes da validação.
3. `limitador.registrar(ip)`.
4. `!smtpProperties.habilitado()` → `EnvioIndisponivelException`.
5. `emailSender.enviar(destino, assunto, corpo, email)`. Uma `MessagingException` vira `EnvioIndisponivelException`, com log de erro.
   - **Assunto:** `"Pedido de demonstração - " + empresa + " (" + rótulo do perfil + ")"`, com os rótulos "Empresa de entrega" e "Companhia aérea".
   - **Corpo:** nome, empresa, perfil, e-mail, telefone ("não informado" quando vazio), mensagem, e a data e hora em `milebag.fuso-horario`.

- [ ] **Testes primeiro** (`DemonstracaoServiceTest`, com `EmailSender`, `SmtpProperties` e limitador simulados):
  - `pedidoValidoEnviaParaODestinoComReplyToDoInteressado`: `verify(emailSender).enviar(eq("marillia.dev@gmail.com"), contains("Transportes Exemplo (Empresa de entrega)"), contains("Ana Lima"), eq("ana@exemplo.com"))`;
  - `campoIscaPreenchidoNaoEnviaENaoFalha` e `preenchimentoRapidoNaoEnvia` (`preenchidoEmMs = 800`): `verify(emailSender, never())`;
  - `semConsentimentoResponde400`, `emailInvalidoResponde400`, `telefoneComLetrasResponde400` e `mensagemAcimaDe2000Responde400`: `RegraNegocioException`;
  - `smtpDesligadoResponde503`: `EnvioIndisponivelException`, e o e-mail não é chamado;
  - `falhaNoEnvioResponde503`: o `EmailSender` lança `MessagingException` → `EnvioIndisponivelException`;
  - `LimitadorPedidosDemonstracaoTest`:
    - `cincoPedidosPassamOSextoEBloqueado`;
    - `outroIpNaoEAfetado`;
    - `janelaVencidaLibera` (relógio injetável, `Clock`).
- [ ] Rodar `mvn -q test -Dtest='DemonstracaoServiceTest,LimitadorPedidosDemonstracaoTest'` e confirmar que **falha** (as classes ainda não existem).
- [ ] Implementar as classes e interfaces acima.
- [ ] Rodar os dois testes e confirmar que **passam**. Depois rodar `mvn -q test`: a suíte inteira verde, com os 3 Testcontainers rodados à parte se faltar memória, como na HU37.
- [ ] Commit `feat(demonstracao): pedido de demonstracao pela pagina institucional, enviado por e-mail (HU38)`.

## T003 — App: rota `/`, cabeçalho fixo e esqueleto da página

**Arquivos (`mile_bag_app`):**
- `package.json`: adicionar `motion`, com versão exata publicada há mais de duas semanas (conferir com `npm view motion time`).
- Criar `src/features/institucional/index.ts` (exporta `PaginaInstitucional`), `components/PaginaInstitucional.tsx`, `components/CabecalhoInstitucional.tsx`, `constantes.ts` e `institucional.css`.
- Criar `src/shared/utils/i18n/textos/{pt,es,en}/institucional.ts` e registrar em cada `index.ts`.
- Alterar `src/App.tsx`: `const PaginaInstitucional = lazy(() => import("./features/institucional").then((m) => ({ default: m.PaginaInstitucional })))` e `<Route path="/" element={<Suspense fallback={null}><PaginaInstitucional /></Suspense>} />`. A rota `*` não muda.

**Interfaces:**
- `constantes.ts`:
  - `WHATSAPP = "5562981057152"`;
  - `function linkWhatsApp(mensagem: string): string`, que devolve `https://wa.me/5562981057152?text=<encodeURIComponent>`.
- `PaginaInstitucional`: se `obterToken() && obterPapel()`, devolve `<Navigate to={rotaInicialDo(obterPapel())} replace />`.
- `CabecalhoInstitucional`:
  - `position: sticky; top: 0`;
  - a marca;
  - `<Link to="/login">{t.institucional.entrar}</Link>` sempre visível;
  - o botão "Pedir demonstração" (âncora `#demonstracao`);
  - o `SeletorIdioma`.
  - No celular, "Entrar" e "Pedir demonstração" continuam visíveis; só o seletor de idioma pode ir para o rodapé.
- Tokens visuais em `institucional.css`, por variáveis: `--inst-fundo: #0b1530`, `--inst-azul: #2563eb` e `--inst-amarelo: #ffc21a`. O CSS é importado só pela página, para ficar no pedaço carregado sob demanda.

- [ ] Instalar `motion`, criar o esqueleto (cabeçalho e topo com título e subtítulo nos três idiomas) e a rota.
- [ ] `npm run build` e `npm run lint` sem erros, e `npm run format:check` passando.
- [ ] Commit `feat(institucional): rota publica / com cabecalho fixo e Entrar visivel (HU38)`.

## T004 — App: seções e a jornada da mala animada

**Arquivos:** criar em `src/features/institucional/components/`:
- `SecaoProblema.tsx`;
- `JornadaDaMala.tsx`;
- `SecaoPublicos.tsx`, com abas no celular e duas colunas a partir de 900 px;
- `SecaoDiferenciais.tsx`;
- `SecaoComoComecar.tsx`;
- `RodapeInstitucional.tsx`.

Também completar os textos `institucional.ts` em pt, es e en.

**Interfaces:**
- `JornadaDaMala` desenha a linha (SVG `path`) com `useScroll` e `useTransform` do `motion/react` ligados a `pathLength`, e o ícone da mala segue a linha.
- As paradas vêm de `type Parada = { id: string; titulo: string; texto: string; imagem: string; alt: string; hu: string }`, nesta ordem: `registrar`, `encaminhar`, `motorista`, `acompanhar`, `comprovante`, `fechamento`.
- Na última seção (`#demonstracao`) a mala chega à porta e aparece o selo "Entregue".
- Seções e cartões entram com `motion.div` (`whileInView`, `viewport={{ once: true }}`).
- Movimento reduzido: `useReducedMotion()` → sem `initial` ou transformações, linha já completa.

- [ ] Implementar as seções com os textos do `design.md`. Nenhuma frase pode prometer número, cliente ou preço.
- [ ] Build, lint e format verdes.
- [ ] Commit `feat(institucional): secoes da pagina e jornada da mala animada pela rolagem (HU38)`.

## T005 — Telas do app para a jornada

**Arquivos:**
- Criar `public/institucional/{registrar,encaminhar,motorista,acompanhar,comprovante,fechamento}.webp`, até 120 KB cada, 720 px de largura.
- Criar `public/institucional/og-milebag.png` (1200×630).
- Roteiro de captura `e2e/hu38-telas.mjs`, no scratchpad, com o Playwright em 412×915.

- [ ] **Capturar na homologação**, só com os dados de teste (empresa dev, companhia ZZ, passageiro fictício):
  - registrar (HU34);
  - formulário de encaminhamento (HU37);
  - cartão do motorista com o selo (HU32/37);
  - acompanhamento (HU31);
  - comprovante (HU06);
  - fechamento (HU12).
- [ ] Converter para WebP (`sharp`, instalado só no scratchpad) e conferir cada imagem: nenhum dado real de pessoa.
- [ ] Gerar a imagem de compartilhamento (`og-milebag.png`) a partir da própria página: topo renderizado em 1200×630.
- [ ] Ligar as imagens às paradas, com `loading="lazy"` e `alt` traduzido.
- [ ] Commit `feat(institucional): telas do app na jornada e imagem de compartilhamento (HU38)`.

## T006 — App: formulário de demonstração

**Arquivos:**
- Criar `src/features/institucional/components/FormularioDemonstracao.tsx`, `services/demonstracaoService.ts` e `types/index.ts`.

**Interfaces:**
- `type PerfilCliente = "EMPRESA_ENTREGA" | "COMPANHIA_AEREA"`.
- `type PedidoDemonstracao = { nome; empresa; perfil: PerfilCliente; email; telefone?; mensagem?; consentimento: boolean; site: string; preenchidoEmMs: number }`.
- `pedirDemonstracao(pedido: PedidoDemonstracao): Promise<void>`, que chama `requisitar<void>("/api/v1/publico/demonstracao", { metodo: "POST", corpo: pedido })`.
- **Campo-isca `site`:** um `<input>` fora da tela (`position:absolute; left:-9999px`), com `tabIndex={-1}`, `autoComplete="off"` e `aria-hidden`.
- `preenchidoEmMs = Date.now() - montadoEm`.
- **Estados:**
  - **enviando:** botão desabilitado com "Enviando…";
  - **sucesso:** mensagem com `role="status"` e o botão de WhatsApp;
  - **erro:** `Alerta` com a mensagem da API (`mensagemDeErro`) e o botão de WhatsApp.
- **Validação nativa:** `required`, `type="email"`, `maxLength` igual ao da API.

- [ ] Implementar; textos nos três idiomas, incluindo o consentimento e o aviso LGPD do rodapé.
- [ ] Build, lint e format verdes.
- [ ] Commit `feat(institucional): formulario de pedido de demonstracao e WhatsApp (HU38)`.

## T007 — Busca e compartilhamento

**Arquivos:**
- Alterar `index.html`: `<title>Milebag — da esteira do aeroporto à porta do passageiro</title>`, `meta description`, `link rel="canonical" href="https://www.milebag.com.br/"` e Open Graph e Twitter (`og:url`, `og:image` = `https://www.milebag.com.br/institucional/og-milebag.png`, `og:locale` `pt_BR`).
- Criar `public/robots.txt`: `Allow: /`; `Disallow:` `/motorista`, `/admin`, `/plataforma`, `/companhia`, `/acompanhar`, `/login`, `/convite`, `/convites`, `/esqueci-senha` e `/redefinir-senha`; `Sitemap: https://www.milebag.com.br/sitemap.xml`.
- Criar `public/sitemap.xml` (só `https://www.milebag.com.br/`).
- `CHANGELOG.md`: entrada da HU38.

- [ ] Implementar e conferir que o service worker do PWA não intercepta `robots.txt` nem `sitemap.xml` (abrir em `localhost:8081/robots.txt` depois da implantação).
- [ ] Commit `feat(institucional): titulo, descricao, Open Graph, robots e sitemap (HU38)`.

## T008 — Plano de divulgação

**Arquivos:** criar `marketing/plano-divulgacao.md` em `mile_bag_documentacao`, com a skill de marketing.

**Conteúdo:**
- posicionamento e mensagens para cada público;
- canais: LinkedIn (empresa e, opcional, perfil pessoal), WhatsApp Business e Perfil da Empresa no Google;
- calendário de 90 dias com temas e formatos;
- prospecção direta, com lista de alvos por tipo e aeroporto e roteiros de abordagem por e-mail, LinkedIn e WhatsApp;
- o que medir: visitas, cliques no WhatsApp e pedidos de demonstração.

Nada de promessa de resultado nem de números inventados.

- [ ] Escrever e commitar `docs(HU38): plano de divulgacao para empresas de entrega e companhias aereas`.

## T009 — Validação na homologação

- [ ] Parar o Valhalla, implantar `feature/HU38-pagina-institucional` (API e app) com `scripts/implantar.sh` e esperar a API `healthy`.
- [ ] **Teste ponta a ponta** `e2e/hu38.mjs`, com Playwright em `http://localhost:8081`, cobrindo:
  - página em `/`, com o cabeçalho e "Entrar" levando a `/login`;
  - os três idiomas;
  - `celular 360`: sem rolagem horizontal (`scrollWidth <= innerWidth`), "Entrar" visível depois de rolar até o fim;
  - `movimento reduzido` (`reducedMotion: "reduce"`): seções com opacidade 1;
  - `logado vai para a área`: com token de motorista vai para `/motorista`, com o de administrador de tenant vai para `/admin`;
  - formulário com SMTP desligado: mensagem de erro com WhatsApp, sem sucesso;
  - campo-isca: 204 sem e-mail; `limite`: o 6º envio dá 429 com mensagem legível;
  - link do WhatsApp com `wa.me/5562981057152`;
  - `robots.txt` e `sitemap.xml` servidos;
  - `/motorista` sem mudança.
- [ ] **Envio real** só com a autorização da usuária e um remetente SMTP no `.env` da homologação: um pedido de teste chega a marillia.dev@gmail.com com `Reply-To` correto.
- [ ] Lighthouse (celular) na página: anotar desempenho, acessibilidade, boas práticas e SEO.
- [ ] Religar o Valhalla.
- [ ] Marcar T001–T009 no `tasks.md`; commit `docs(HU38): validacao na homologacao concluida (T009)`.

## T010 — Pull Requests

- [ ] Push das três branches e PRs para a `main` (documentação, API e app), sem atribuição de IA, com a descrição do que mudou e da verificação, no formato dos PRs da HU37.
