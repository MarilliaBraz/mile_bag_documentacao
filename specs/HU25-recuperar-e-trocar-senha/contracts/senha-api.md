# Contrato de API: Recuperar e trocar senha (HU25)

## `POST /api/v1/auth/esqueci-senha` (público)
- **Request**: `{ login }`. **204** sempre (exista ou não a conta). Só quem tem login com `@`, conta ativa e dentro do limite (3/h) recebe o e-mail.

## `POST /api/v1/auth/redefinir-senha` (público)
- **Request**: `{ token, senha }` (senha com ao menos 8 caracteres). **204**. **400**: senha curta, ou token inválido/usado/expirado. Derruba as sessões abertas da conta.

## `POST /api/v1/auth/senha` (logado)
- **Request**: `{ senhaAtual, novaSenha }`. **200**: `{ token }` — token novo do próprio usuário. **401**: senha atual errada. **400**: nova senha curta. **429**: bloqueio por tentativas.
