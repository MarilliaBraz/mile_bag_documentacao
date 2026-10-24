# HU20 — Registrar marcos de progresso da entrega em campo

**Persona:** Motorista

**Como** motorista,
**eu quero** registrar que estou a caminho do endereço e que cheguei ao local,
**para que** o passageiro seja avisado automaticamente do andamento da entrega, sem que eu precise fazer isso por outro canal.

**Requisito(s) relacionado(s):** RF19, RD05, RI14

**Critérios de aceite:**
- Durante a execução de uma entrega, devo poder registrar os marcos "a caminho do endereço" e "chegada no endereço", cada um com uma ação de um toque (RI02, RI14).
- Registrar esses marcos não pode ser pré-condição para registrar o comprovante de entrega (HU06) ou uma ocorrência (HU07) — devo poder pular direto para o desfecho a qualquer momento.
- O primeiro registro de cada marco na viagem deve disparar automaticamente uma notificação ao passageiro na mesma conversa da entrega (HU18/RF17), quando houver contato disponível (RD02). Um marco já registrado aparece com o horário e não reenvia o aviso.
- O marco mais recente de cada entrega deve ficar visível no painel de entregas do dia (HU19).
