# Contrato de API: Autenticação (HU22)

## `POST /api/v1/auth/login`

Público (sem JWT).

- **Request**: `{ "login": string, "senha": string }`. Para usuários de empresa o `login` é o e-mail cadastrado (convite de HU15); a comparação ignora maiúsculas/minúsculas. Para o administrador da plataforma é o login da conta (`admin` em desenvolvimento).
- **Response 200**: `{ "token": string, "papel": "MOTORISTA" | "ADMINISTRADOR_TENANT" | "ADMINISTRADOR_PLATAFORMA" }`. O JWT leva `sub` (id do usuário), `papel` e, exceto para a plataforma, `tenantId`.
- **Response 401** (`type: .../erros/credenciais-invalidas`): login inexistente ou senha errada — mesma mensagem nos dois casos.
- **Response 429** (`type: .../erros/login-bloqueado`): 5 falhas seguidas para o mesmo login; bloqueio de 15 minutos, inclusive para a senha certa.
