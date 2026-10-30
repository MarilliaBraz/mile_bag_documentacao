# Fase 0 — Pesquisa e Decisões Técnicas: HU20

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

## 1. Reaproveitar o endpoint de checkpoint de HU04, em vez de criar um novo

**Decision**: Os marcos "a caminho"/"chegada" são registrados pelo mesmo endpoint `POST /api/v1/entregas/{entregaId}/viagem/checkpoints`, já definido em `../HU04-iniciar-viagem-rota-congelada/contracts/viagem-api.md` — essa HU já previa explicitamente esse uso ("Usado pelos fluxos de HU19/HU20 ao marcar 'a caminho'/'chegada'").

**Rationale**: `CheckpointGps` (HU04) já modela exatamente o que os marcos precisam: tipo, coordenadas (opcionais), horário. Criar um endpoint ou entidade paralela duplicaria essa modelagem sem necessidade (princípio de simplicidade).

**Alternatives considered**: Nenhuma — a reutilização já estava prevista no desenho de HU04.

## 2. Como lidar com a dependência de HU18 (spec-kit gerado depois desta HU) para a notificação

**Decision**: Definir a interface `MensagemService.notificarAutomatica(entregaId, tipoEvento)` como o ponto de integração esperado, chamada por `ViagemService.registrarCheckpoint` (HU04) a cada marco. Enquanto HU18 não estiver *implementada* (mesmo já com spec-kit gerado — `../HU18-trocar-mensagens-passageiro/`), essa chamada é um *no-op* documentado (ou uma interface com implementação vazia) — o registro do marco em si (FR-001–FR-004, FR-006, FR-007) funciona de ponta a ponta independentemente.

**Rationale**: HU20 não pode ficar bloqueada esperando HU18 (mensageria) ser implementada — o valor de campo do registro do marco (visibilidade no painel, HU19) já é entregável sozinho. Definir a interface agora, mesmo antes da implementação de HU18, evita retrabalho de acoplamento quando ela for concluída: `ViagemService` já chama o método certo, só falta a classe concreta (ver `../HU18-trocar-mensagens-passageiro/tasks.md` T026).

**Alternatives considered**: Esperar HU18 estar pronta antes de iniciar HU20 — descartado, atrasaria sem necessidade um recurso que os entregadores já validam em campo (reclamações de horário não avisado, `../../evidencias/reclame-aqui-pack-and-go.md`) e que não depende tecnicamente de HU18 para a parte de registro/visibilidade.

## 3. Marco repetido: registra, mas não reenvia o aviso (revisado em 2026-10-24)

**Decision**: Um novo registro do mesmo marco na mesma viagem continua criando um `CheckpointGps` (histórico), mas a notificação ao passageiro (FR-005) só sai no **primeiro** registro de cada marco. No app, o marco registrado passa a mostrar o horário e fica desabilitado.

**Revisão (2026-10-24)**: a decisão original (sem deduplicação) deixou em aberto o que fazer com a notificação repetida. No teste em homologação, cada toque a mais reenviava a mensagem ao passageiro; a resposta escolhida foi suprimir o aviso repetido.

**Rationale**: O passageiro não deve receber o mesmo aviso várias vezes por um toque duplo ou repetido. Manter o registro no histórico preserva a auditoria e o painel (HU19), que segue mostrando o mais recente.

**Alternatives considered**: Recusar o segundo registro na API (409) — descartado: outros clientes ou uma repetição legítima não devem falhar, basta não reavisar. Manter o reenvio a cada toque (decisão original) — descartado pelo incômodo ao passageiro.
