# Tasks: HU33 — Cadastrar companhias aéreas e seus funcionários

- [x] T001 `V40__companhia_aerea.sql`; `Tenant` com tipo e código IATA; papéis novos
- [x] T002 `TenantService.cadastrarCompanhia`/`listarCompanhias`, `CompanhiaAereaController`; convite com o papel do tipo
- [x] T003 `CadastroContasService` extraído de `MotoristaService`; `FuncionarioCompanhiaService` e controller
- [x] T004 `SecurityConfig` (perfis novos e bloqueios cruzados); `DevUsuariosSeeder` com a companhia de teste
- [x] T005 Testes da API: 276 testes, nenhuma falha (os de motoristas rodando sobre a base comum)
- [x] T006 App: `CadastroContas` compartilhado; motoristas migrados
- [x] T007 App: companhias na plataforma; área `/companhia` (funcionários e início); login e rotas por papel; textos pt/es/en
- [x] T008 Validação na homologação (2026-10-28, Playwright): plataforma lista a companhia de teste e cadastra outra (convite enviado); IATA repetido → 409 e IATA inválido → 400 (API); ativar o convite criou `ADMINISTRADOR_COMPANHIA`, que entra em `/companhia/funcionarios`; o administrador cadastrou um funcionário, um lote de 2 (1 criado com senha gerada, 1 com login repetido) e desativou uma funcionária, que não entra mais; o funcionário entra em `/companhia/inicio`; 403 cruzados (companhia → motoristas/painel; funcionário → funcionários/BDO/entregas; empresa → funcionários/plataforma; motorista → funcionários); telas redirecionam cada perfil à própria área; regressão: tela de motoristas e lote iguais, 33 verificações de telas e bloqueios das HUs anteriores sem falha
