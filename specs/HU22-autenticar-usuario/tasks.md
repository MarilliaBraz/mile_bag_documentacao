# Tasks: HU22 — Autenticar por login e senha

- [x] T001 Migração `V27__criar_tabela_usuario_plataforma.sql` (`usuario_plataforma`, sem RLS) em `mile_bag_api`
- [x] T002 `UsuarioPlataforma` + `UsuarioPlataformaRepository`; `UsuarioRepository.findByEmailIgnoreCase`
- [x] T003 `AutenticacaoService` (busca na plataforma e em cada tenant, hash falso para não vazar existência pelo tempo de resposta) e `LimitadorTentativasLogin`
- [x] T004 `AutenticacaoController` (`POST /api/v1/auth/login`, público em `SecurityConfig`) e erros 401/429 em `GlobalExceptionHandler`
- [x] T005 `DevUsuariosSeeder` (contas padrão de desenvolvimento, com trava pelo segredo do JWT) e `milebag.dev.seed-usuarios` em `application-dev.yml`
- [x] T006 Testes: `AutenticacaoServiceTest` (6 cenários)
- [x] T007 Front-end: `shared/auth/Login.tsx` (substitui a tela provisória de colar token), `BotaoSair`, redirecionamento por papel
- [x] T008 Validação: **API real** — login dos 3 perfis, 401, bloqueio (429), token do admin da plataforma aceito em `/plataforma/**` e recusado (403) em `/tarifas`. **Navegador** — `/login` renderiza com botão desabilitado sem dados, sem token `/motorista` volta ao login, cada papel é levado à sua área e barrado nas dos outros, Sair descarta o token. **Não feito no navegador**: digitar a senha no formulário (o ambiente de automação não digita senhas); o mesmo caminho foi exercitado pela API.
- [ ] T009 (pendente) Trocar/recuperar senha, sessão renovável e revogação de token — fora do escopo pedido
