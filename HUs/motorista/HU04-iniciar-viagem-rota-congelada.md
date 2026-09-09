# HU04 — Iniciar a viagem e registrar o trajeto real

> **Nota (2026-09-09):** nome do arquivo mantido por compatibilidade com `specs/HU04-iniciar-viagem-rota-congelada/` (ciclo spec-kit já gerado sobre o modelo antigo). O conteúdo abaixo substitui o modelo de "rota congelada" — ver `evidencias/analise-fluxograma-ativmob.md` §3.2 e RN02/RD04/RN14 revisados na mesma sessão. `specs/` ainda não foi regenerado.

**Persona:** Motorista

**Como** motorista,
**eu quero** iniciar a viagem e poder ajustar a rota sempre que precisar durante o trajeto,
**para que** eu consiga lidar com problemas reais na estrada (trânsito, obras, desvios) sem ficar travado numa rota única, e a empresa ainda consiga conferir a quilometragem que eu realmente rodei.

**Requisito(s) relacionado(s):** RF03, RF04, RD04, RN02, RN14

**Critérios de aceite:**
- Ao iniciar a viagem, o sistema deve registrar o ponto de partida (coordenadas GPS e horário) (RD04).
- Devo poder recalcular a rota (HU03) quantas vezes forem necessárias durante a execução, sem bloqueio — cada cálculo usado fica registrado no histórico do trajeto (RD04), sem apagar os anteriores.
- Se o trajeto final divergir significativamente da rota inicialmente sugerida, devo informar uma justificativa antes de encerrar a entrega — mas nunca sou impedido de concluir por causa disso (RN14).
- O valor de quilometragem, pedágio e tempo usado no meu pagamento deve ser sempre reconstituível a partir da sequência de cálculos e checkpoints registrados durante a viagem (RN02).
