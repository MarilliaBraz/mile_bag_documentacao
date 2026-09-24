# Tasks: HU27 — Cadastrar motoristas em lote

- [x] T001 `MotoristaService.criarEmLote` (linhas independentes, login repetido no lote, senha gerada com `SecureRandom`) e `POST /api/v1/motoristas/lote`
- [x] T002 Testes: 3 em `MotoristaServiceTest`
- [x] T003 Front-end: `LoteMotoristas` (colar linhas com `;`, tabulação ou `,`, cabeçalho ignorado, resultado por linha, aviso e CSV das senhas geradas)
- [x] T004 Validação **contra a API real**: lote de 7 linhas → 3 criados e 4 com erro (login repetido no lote, login já existente, nome vazio, senha curta), nenhuma conta criada para as com erro, o login com a **senha gerada** e com a **informada** entra, lote vazio e com 101 linhas → 400, motorista → 403, a senha gerada **não aparece no log** da API. **Na tela:** 5 linhas coladas em `;`, `,` e tabulação (cabeçalho ignorado, botão "Cadastrar 5") → 3 criados / 2 com erro, senhas geradas exibidas, aviso e botão de CSV, lista recarregada. Não digitei senhas no navegador (as linhas não as traziam).
