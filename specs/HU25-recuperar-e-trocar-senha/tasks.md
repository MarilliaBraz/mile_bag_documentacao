# Tasks: HU25 — Recuperar e trocar a própria senha

- [x] T001 `V31__criar_tabela_redefinicao_senha.sql`, `RedefinicaoSenha`, `RedefinicaoSenhaRepository`
- [x] T002 `RecuperacaoSenhaService` (`solicitar`/`redefinir`), `LimitadorSolicitacoes`, e-mail pelo `EmailSender`
- [x] T003 `TrocaSenhaService` e os três endpoints em `AutenticacaoController`
- [x] T004 Testes: `RecuperacaoSenhaServiceTest` (8), `TrocaSenhaServiceTest` (5)
- [x] T005 Front-end: `EsqueciSenha`, `RedefinirSenha`, `TrocarSenha` (`/conta/senha`), link no login e nos menus; rota `/convites/:token` (caminho do e-mail de convite)
- [x] T006 Validação **contra API, PostgreSQL e Postfix+Dovecot reais**: pedido para conta real / inexistente / sem `@` (204 nos três; e-mail só para a real, com o link na caixa do usuário), senha curta 400, token inválido 400, redefinição 204, reuso 400, senha antiga 401, sessão antiga 403, senha nova 200; "minha senha": atual errada 401, troca devolve token novo, o anterior cai (403) e o novo vale, login com a senha nova; limite de 3 e-mails por hora (3 recebidos após 4 pedidos); administrador da plataforma troca a própria senha. **No navegador**: página "Esqueci minha senha" com resposta genérica, link no login, `/redefinir-senha/:token` com botão desabilitado sem senha, `/convites/:token` renderiza. **Não feito no navegador**: os campos de senha (o ambiente de automação não digita senhas) — o mesmo caminho foi exercitado pela API.
