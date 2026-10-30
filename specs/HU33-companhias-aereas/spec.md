# Feature Specification: HU33 — Cadastrar companhias aéreas e seus funcionários

**Feature Branch**: `feature/HU33-companhias-aereas`

**Created**: 2026-10-28

**Status**: Implementada

**Origem**: sessão de trabalho de 2026-10-28, a pedido da administração/product owner. Primeira de quatro HUs do cadastro de bagagens encontradas (HU33 companhias e funcionários; HU34 bagagem com etiqueta; HU35 bagagem sem etiqueta; HU36 consulta, ficha e exportação). HU em `../../HUs/administrador-plataforma/HU33-cadastrar-companhias-aereas.md`. Requisitos: RF26, RD19.

## Decisões da sessão

- Cada companhia aérea é um tenant isolado (RD19); a única exceção prevista é a busca nacional por número de etiqueta (HU36).
- Companhia aérea não tem plano de assinatura.

## User Scenarios & Testing

### User Story 1 - A plataforma cadastra a companhia (Priority: P1)

1. **Given** o administrador da plataforma em "Companhias aéreas", **When** informa identificador, nome, código IATA (2 letras) e e-mail do primeiro administrador, **Then** a companhia é criada e o convite é enviado (mesmo fluxo de HU15).
2. **Given** um código IATA já usado por outra companhia, **Then** **409** "Já existe uma companhia aérea com este código IATA."; identificador repetido (de empresa ou companhia) também **409**.
3. **Given** código fora do formato (duas letras ou letra+número, ex.: `G3`, `LA`, `AD`), **Then** **400**.
4. **Given** a lista de companhias, **Then** mostra nome, código IATA, identificador e data de cadastro.

### User Story 2 - O primeiro administrador ativa a conta (Priority: P1)

1. **Given** o convite de uma companhia aérea, **When** o administrador define a senha, **Then** a conta é criada com o perfil `ADMINISTRADOR_COMPANHIA` (não `ADMINISTRADOR_TENANT`) e o login leva à área da companhia.

### User Story 3 - O administrador da companhia cadastra os funcionários (Priority: P1)

1. **Given** o administrador da companhia em "Funcionários", **Then** pode cadastrar um a um ou em lote, editar nome e login, ativar/desativar e redefinir senha — mesmas regras e mensagens do cadastro de motoristas (HU23, HU26, HU27), com "funcionário" no lugar de "motorista".
2. **Given** um funcionário desativado, **Then** ele não entra e as sessões abertas são encerradas.
3. **Given** um id de motorista ou de administrador, **Then** os endpoints de funcionários respondem **404** (só enxergam `FUNCIONARIO_COMPANHIA` do próprio tenant).

### User Story 4 - Isolamento (Priority: P1)

1. Perfis da companhia recebem **403** nas funções exclusivas das empresas de entrega (motoristas, tarifas, configurações, fechamentos, emergências, notificações, posição); perfis das empresas recebem **403** nas funções da companhia.
2. O funcionário entra e é levado à área da companhia (início com o próprio nome e "Sair"; o registro de bagagens chega na HU34).

## Requirements

- **FR-001**: V40 — `tenant.tipo` (`EMPRESA_ENTREGA` padrão | `COMPANHIA_AEREA`) e `tenant.codigo_iata` (obrigatório e único entre companhias, vazio nas empresas).
- **FR-002**: papéis `ADMINISTRADOR_COMPANHIA` e `FUNCIONARIO_COMPANHIA`; o convite cria o administrador com o papel do tipo do tenant.
- **FR-003**: `CadastroContasService` (base comum) com `MotoristaService` e `FuncionarioCompanhiaService` como especializações por papel — sem duplicar as regras.
- **FR-004**: endpoints em `contracts/companhias-api.md`; `SecurityConfig` com os perfis novos e os endpoints das empresas fechados aos perfis da companhia.
- **FR-005**: app — "Companhias aéreas" no menu da plataforma; área `/companhia` com "Funcionários" para o administrador e um início para o funcionário; a tela de motoristas vira um componente compartilhado de cadastro de contas.
- **FR-006**: homologação — companhia de teste `companhia-dev` (código `ZZ`), com as contas `companhia` (administrador) e `funcionario`.

## Assumptions

- O código IATA não é validado contra uma lista oficial: basta o formato (duas posições, letras ou letra+dígito).
- Endpoints que hoje só exigem autenticação (painel do motorista, BDO, entregas) continuam protegidos pelo isolamento por tenant; uma companhia não tem dados nessas tabelas. Os mais sensíveis ficam também restritos por perfil (FR-004).
