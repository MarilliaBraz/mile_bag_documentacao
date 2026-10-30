# Feature Specification: HU30 — Acionar alerta de emergência

**Feature Branch**: `feature/oportunidades-campo-hu28-hu30`

**Created**: 2026-10-22

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart)

**Origem**: `evidencias/analise-oportunidades.md` §2.4 (pesquisa com entregadores, Q30/Q31/Q33). HU em `../../HUs/motorista/HU30-acionar-alerta-emergencia.md`. Requisitos: RF23, RD16, RI18.

## User Scenarios & Testing

### User Story 1 - O motorista pede ajuda (Priority: P1)

1. **Given** qualquer tela do app do motorista, **When** ele toca no ícone de emergência do cabeçalho e em "Enviar alerta de emergência", **Then** o alerta é registrado com posição (se o GPS responder em até 5 s), horário e entrega em andamento, e a tela confirma "Alerta enviado às HH:MM".
2. **Given** a tela de emergência, **Then** "Ligar 190 (Polícia)" está sempre no topo; sem conexão, a tela avisa que o alerta não pode ser enviado e não oferece o envio.
3. **Given** um alerta aberto, **When** o motorista aciona de novo, **Then** recebe o mesmo alerta (**200**, `novo = false`) e os administradores não são avisados outra vez.
4. **Given** acionado por engano, **Then** "Cancelar alerta" o encerra como `CANCELADO`; só o próprio motorista cancela (**403** para outro).

### User Story 2 - A empresa atende (Priority: P1)

1. **Given** um alerta novo, **Then** cada administrador ativo do tenant cujo login é um e-mail recebe "[Milebag] EMERGENCIA: <motorista> acionou o alerta", com horário e link do OpenStreetMap para a posição; falha no envio não impede o registro.
2. **Given** alerta aberto, **Then** uma faixa vermelha aparece em todas as telas do back-office do tenant ("Ver agora").
3. **Given** a tela Emergências, **When** o administrador marca como atendido (observação opcional), **Then** o alerta vai para o histórico (`ATENDIDO`, autoria e horário); a faixa some na hora.
4. Motorista não lista alertas (**403**); um tenant não vê alertas de outro (RLS).

## Requirements

- **FR-001**: V34 — `alerta_emergencia` com RLS, `CHECK` de coordenadas e índice único parcial (um `ABERTO` por motorista).
- **FR-002**: domínio `business/emergencia` (`AlertaEmergencia`, `AlertaEmergenciaService`, `NotificadorEmergencia`, controller); `UsuarioConsultaService` (business/tenant) como ponto de leitura de contas para outros domínios.
- **FR-003**: lock transacional por motorista (`pg_advisory_xact_lock`, mesmo padrão de `PropostaRotaRepository`) contra o duplo toque.
- **FR-004**: contrato em `contracts/emergencia-api.md`; perfis por rota em `SecurityConfig`.

## Notas / limites conhecidos

- **Não substitui o 190** nem é um serviço de atendimento operado pela plataforma: depende de um administrador do tenant ler o e-mail ou estar com o back-office aberto.
- **Sem conexão o alerta não é enfileirado**: um alerta entregue horas depois seria enganoso. A tela orienta a ligar para o 190.
- Administrador cujo login não é e-mail (permitido desde HU26) não recebe o aviso por e-mail, só a faixa no back-office. Avaliar, em decisão futura, um "e-mail de emergência" configurável por tenant (HU11).
- O e-mail é enviado dentro da transação do registro; se o commit falhasse depois do envio (improvável: `saveAndFlush` antes do envio), o aviso apontaria um alerta inexistente.
