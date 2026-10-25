# Feature Specification: HU22 — Autenticar por login e senha

**Feature Branch**: `HU22-autenticar-usuario`

**Created**: 2026-09-24

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart; ver Notas)

**Origem**: pedido direto em sessão de 2026-09-24 ("use um login e senha padrão. Login admin e senha 12345678"). **Não existe HU de origem em `../../HUs/`**: o `JwtService` já declarava que "o fluxo de login pertence a uma história de usuário ainda não especificada no backlog". Esta pasta fecha essa lacuna; convém promover a uma HU formal em `../../HUs/`.

## User Scenarios & Testing

### User Story 1 - Entrar no sistema com login e senha (Priority: P1)

Como usuário (motorista, administrador de uma empresa ou administrador da plataforma), quero entrar informando login e senha, para acessar a área do meu perfil sem precisar de um token colado à mão.

**Acceptance Scenarios**:

1. **Given** credenciais corretas, **When** entro, **Then** recebo um JWT e a tela me leva à área do meu papel (`/motorista`, `/admin` ou `/plataforma`).
2. **Given** login inexistente **ou** senha errada, **When** entro, **Then** recebo a **mesma** resposta 401 ("Login ou senha inválidos"), sem revelar qual dos dois falhou.
3. **Given** 5 senhas erradas seguidas para o mesmo login, **When** tento de novo (mesmo com a senha certa), **Then** recebo 429 por 15 minutos.
4. **Given** um token de um papel, **When** abro a área de outro papel, **Then** volto para a minha própria área (a API continua sendo quem autoriza de fato).
5. **Given** que estou logado, **When** toco em Sair, **Then** o token local é descartado e volto ao login.

## Requirements

- **FR-001**: `POST /api/v1/auth/login` é público e devolve `{ token, papel }` (contrato em `contracts/autenticacao-api.md`).
- **FR-002**: O administrador da plataforma (sem tenant) vive em `usuario_plataforma` (sem RLS); os demais em `usuario` (por tenant, RLS). O login procura primeiro na plataforma e depois em cada tenant.
- **FR-003**: Senhas só existem como hash BCrypt.
- **FR-003a**: Token ausente, inválido, expirado ou de sessão revogada recebe **401** `sessao-expirada`; usuário autenticado sem o papel exigido recebe **403** `acesso-negado` (ambos em `application/problem+json`). No app, token vencido leva ao login com o aviso "Sua sessão expirou", e um 401 `sessao-expirada` no meio do uso abre o diálogo "Entrar de novo"; depois de entrar, o usuário volta à tela onde estava.
- **FR-004**: Contas padrão de **desenvolvimento** (`admin` — plataforma; `empresa` — administrador da empresa `dev`; `motorista`; todas com senha `12345678`) só são criadas com `milebag.dev.seed-usuarios=true` (ligado só em `application-dev.yml`) **e** se o segredo do JWT for o de desenvolvimento.

## Notas / limites conhecidos

- O `motorista` de desenvolvimento existe porque nenhuma HU cria motoristas ainda; sem ele o app do motorista não teria como entrar.
- O bloqueio por tentativas é **em memória** (uma instância); com várias instâncias precisa de armazenamento compartilhado.
- O login vai direto à empresa pela tabela `usuario_login` (V32, mantida por trigger; HU26); não há mais varredura de tenants. O login é único no sistema todo (índice único, V29).
- A recuperação e a troca da própria senha existem (HU25). Não há expiração/renovação de sessão além da expiração do JWT (`MILEBAG_JWT_EXPIRATION_MINUTES`, padrão 60 min), nem logout no servidor; a sessão de uma conta só cai por desativação ou troca de senha (HU23), não por o usuário sair.
