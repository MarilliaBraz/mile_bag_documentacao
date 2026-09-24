# Feature Specification: HU25 — Recuperar e trocar a própria senha

**Feature Branch**: `HU25-recuperar-e-trocar-senha`

**Created**: 2026-09-24

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart)

**Origem**: limite registrado em HU22/HU23 ("não há recuperação de senha pelo próprio usuário"). **Não existe HU de origem em `../../HUs/`**; convém promover a uma HU formal.

## User Scenarios & Testing

### User Story 1 - "Esqueci minha senha" por e-mail (Priority: P1)

1. **Given** uma conta cujo login é um e-mail, **When** o usuário informa esse e-mail em "Esqueci minha senha", **Then** recebe um link de uso único, válido por 60 minutos (`milebag.recuperacao-senha.validade-minutos`).
2. **Given** qualquer login (existente, inexistente, desativado, sem `@`), **When** pede o link, **Then** a resposta é sempre a mesma (204) — não revela quais logins existem.
3. **Given** um link válido, **When** o usuário define uma senha nova (mínimo 8 caracteres), **Then** a senha muda, **todas as sessões abertas caem** e o link não vale mais.
4. **Given** um link já usado, expirado ou inventado, **Then** 400 ("Link de redefinição inválido ou expirado").
5. **Given** um novo pedido para o mesmo usuário, **Then** os links anteriores ainda pendentes são invalidados.
6. **Given** mais de 3 pedidos por hora para o mesmo login, **Then** os excedentes são ignorados em silêncio (sem novo e-mail).

### User Story 2 - "Minha senha" (usuário logado) (Priority: P2)

1. **Given** um usuário logado, **When** informa a senha atual e uma nova (mínimo 8), **Then** a senha muda, as **outras** sessões da conta caem e ele recebe um token novo (continua logado).
2. **Given** a senha atual errada, **Then** 401; 5 erros seguidos bloqueiam a troca por 15 min (mesmo limitador do login).
3. Vale para os três papéis (o administrador da plataforma troca a senha na tabela dele; sem revogação de sessões).

## Requirements

- **FR-001**: `POST /api/v1/auth/esqueci-senha` e `POST /api/v1/auth/redefinir-senha` são públicos; `POST /api/v1/auth/senha` exige login (contrato em `contracts/senha-api.md`).
- **FR-002**: no banco fica só o **hash SHA-256** do token (tabela `redefinicao_senha`, V31, sem RLS — o tenant vem da linha); o token vai só no e-mail.
- **FR-003**: o link do e-mail usa `milebag.convite.url-base` + `/redefinir-senha/{token}`.

## Notas / limites conhecidos

- **Só contas cujo login é um e-mail** recebem o link; motorista com login simples (ex.: `joao`) pede ao administrador (HU23). O administrador da plataforma não usa o "esqueci" (não tem e-mail de login).
- Limitadores em memória (uma instância). O tempo de resposta do "esqueci minha senha" ainda difere entre conta existente (grava e envia) e inexistente; não é um canal confiável, mas existe.
- **Corrigido junto:** o e-mail de convite (HU15) aponta para `/convites/{token}` e a rota do app era `/convite/:token` — o link do e-mail caía no login. Agora as duas rotas valem.
