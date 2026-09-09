# HU03 — Calcular e recalcular a rota da entrega

**Persona:** Motorista

**Como** motorista,
**eu quero** ver as rotas sugeridas até o endereço de entrega, com distância, tempo e pedágios, e poder recalcular a rota sempre que precisar durante o trajeto,
**para que** eu possa escolher a rota mais adequada, traçar uma rota própria, ou me adaptar a problemas reais na estrada sem travar meu trabalho.

**Requisito(s) relacionado(s):** RF03, RD04, RN14

**Critérios de aceite:**
- O sistema deve calcular ao menos uma rota sugerida com distância, tempo estimado e trechos com pedágio.
- Devo poder escolher entre rotas alternativas sugeridas ou traçar uma rota própria (RI03).
- Devo poder repetir esse cálculo quantas vezes for necessário durante a execução da viagem, não só antes de partir — cada cálculo usado fica registrado no histórico do trajeto (RD04), sem descartar os anteriores.
- A navegação acontece dentro do próprio app — o sistema não abre um app de mapas externo para me guiar.
- Se o trajeto final divergir significativamente da rota inicialmente sugerida, devo informar uma justificativa (RN14) antes de encerrar a entrega — sem que isso me impeça de concluí-la.
