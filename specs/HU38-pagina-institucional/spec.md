# Feature Specification: HU38 — Página institucional e pedido de demonstração

**Feature Branch**: `feature/HU38-pagina-institucional`
**Created**: 2026-10-30
**Status**: Draft
**Input**: HU38 (`HUs/visitante/HU38-pagina-institucional.md`), RF31, RI25, desenho aprovado em `design.md`

## User Scenarios & Testing

### User Story 1 - Conhecer o sistema (Priority: P1)

1. **Given** um visitante sem sessão, **When** abre `/`, **Then** vê a página institucional com o cabeçalho fixo ("Entrar" e "Pedir demonstração"), o topo, o problema, a jornada da mala com telas do app, os dois públicos, os diferenciais e como começar.
2. **Given** um usuário logado, **When** abre `/`, **Then** vai para a área do seu papel (`rotaInicialDo`).
3. **Given** a tela de 360 px, **When** rola até o fim, **Then** não há rolagem horizontal e "Entrar" continua visível.
4. **Given** `prefers-reduced-motion: reduce`, **Then** todo o conteúdo aparece sem animação.
5. **Given** o idioma es ou en, **Then** toda a página está traduzida.

### User Story 2 - Pedir demonstração (Priority: P1)

1. **Given** o formulário preenchido com consentimento, **When** envio, **Then** **204** e a confirmação na página; o e-mail chega ao destino configurado com o assunto "Pedido de demonstração - <empresa> (<perfil>)" e `Reply-To` do interessado.
2. **Given** campo obrigatório vazio, e-mail ou telefone fora do formato, mensagem acima de 2000 caracteres ou sem consentimento, **Then** **400**.
3. **Given** o campo-isca preenchido ou o envio em menos de 3 s depois de abrir a página, **Then** **204** sem e-mail.
4. **Given** o 6º pedido do mesmo IP na mesma hora, **Then** **429**.
5. **Given** o SMTP desligado ou falhando, **Then** **503**, e a página mostra o erro com o WhatsApp.
6. **Given** o botão do WhatsApp, **Then** abre `wa.me/5562981057152` com a mensagem pronta.

## Requirements

- **FR-001**: Rota pública `/` no app, carregada sob demanda, sem mudar as rotas existentes nem o `start_url` do PWA.
- **FR-002**: Endpoint público `POST /api/v1/publico/demonstracao` sem gravação em banco (`contracts/demonstracao-api.md`).
- **FR-003**: Destino do e-mail em `milebag.demonstracao.destino` (`MILEBAG_DEMONSTRACAO_DESTINO`, padrão `marillia.dev@gmail.com`); o endereço não aparece na página.
- **FR-004**: Busca e compartilhamento: título, descrição, canonical, Open Graph, `robots.txt` (só `/` indexável) e `sitemap.xml` em `https://www.milebag.com.br`.
- **FR-005**: Nenhum preço, número de clientes, depoimento ou resultado na página.

## Decisões

Ver `design.md` (decisões da usuária e do construtor).
