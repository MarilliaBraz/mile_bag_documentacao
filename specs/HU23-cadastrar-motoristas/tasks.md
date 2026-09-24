# Tasks: HU23 — Cadastrar motoristas

- [x] T001 Migração `V28__adicionar_nome_e_ativo_em_usuario.sql`; `Usuario` ganha `nome`/`ativo` e senha atualizável
- [x] T002 `MotoristaService`, `MotoristaController` e regra em `SecurityConfig`; `AutenticacaoService` recusa contas desativadas e ganha `loginJaExiste` (restaura o tenant da requisição)
- [x] T003 Testes: `MotoristaServiceTest` (6) e 2 novos em `AutenticacaoServiceTest`
- [x] T004 Front-end: `features/back-office/motoristas/` (lista, cadastro, desativar/reativar, nova senha); seletor de motorista em `TarifaForm`; nomes em `TelaTarifas` e `DetalheFechamento`
- [x] T005 Validação **contra API e PostgreSQL reais**: criação (201), login duplicado (409, inclusive com caixa diferente e contra o `admin` da plataforma), senha curta (400), motorista batendo no endpoint (403), desativar → login 401 → reativar → login 200, redefinir senha (antiga 401, nova 200), tentar gerenciar o administrador (404). **No navegador**: lista, Desativar/Reativar, seletor de motorista em tarifas e o nome na tabela. **Não feito no navegador**: os formulários com campo de senha (criar motorista, nova senha) — o ambiente de automação não digita senhas; o mesmo caminho foi exercitado pela API. Nomes no fechamento (`DetalheFechamento`) implementados, mas o cenário sem itens não foi montado.
- [ ] T006 (pendente) Editar nome/login, importar em lote, unicidade de login garantida no banco, e alinhar o limite de motoristas ativos do plano (HU16) a estas contas
