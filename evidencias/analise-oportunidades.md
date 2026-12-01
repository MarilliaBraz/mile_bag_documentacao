# Análise de Oportunidades — Pesquisas de Campo (Set/2026)

**Fontes analisadas:**
- Diagnóstico operacional com uma transportadora parceira (1 resposta, sócio da empresa). Retirado do repositório por confidencialidade; as conclusões abaixo seguem valendo.
- `pesquisa-entregadores.md` (3 respostas, motoristas)
- `reclame-aqui-pack-and-go.md` (5 reclamações públicas)

**Confrontado com:** `requisitos/01-05`, `HUs/` (17 HUs) e `specs/` já existentes.

**Objetivo:** identificar o que essas evidências confirmam do escopo atual (reforço de prioridade) e o que aponta para lacunas ainda não cobertas por nenhuma RF/RN/RD/RI/HU — candidatas a novos itens.

> **Atualização de 2026-11-16** (ver `sessao/2026-11-16.md`): três fatos novos da operação, que não vieram destas pesquisas, ampliam o contexto: (1) as empresas de entrega vão das de grande porte às locais, todas com motoristas terceirizados; (2) depois do BDO por e-mail, parte usa um aplicativo adaptado sem a parte financeira e parte opera só pelo WhatsApp, com fotos e planilhas; (3) as malas que não encontraram o dono são fotografadas e enviadas a um grupo de WhatsApp, problema tratado pelas HU34 a HU36.

---

## 1. Achados que **reforçam** requisitos já existentes

Não exigem nada novo, mas são evidência de campo para justificar prioridade/critério de sucesso já definidos:

| Evidência | Requisito que já cobre |
|---|---|
| Diagnóstico Q9: frequência de precisar comprovar formalmente a entrega = **5/5 (máxima)** | RF06/RN04/RD06 (POD) — confirma que POD é o requisito mais crítico do produto |
| Reclame Aqui #5: "não fornecem nenhuma documentação de prova", "não permitindo ao cliente estar presente e acompanhar" | Valida a motivação original do projeto (rastreabilidade ponta a ponta) — RD05/RD06 |
| Entregadores Q27: "trava ou fecha sozinho" (66,7%), "demora para carregar" (33,3%) | RNF04/RI02 (mínimo de toques, uso em campo) — indica que a meta não está sendo cumprida na prática, mas a RNF já existe |
| Entregadores Q25: satisfação 3/5 no app atual (Ativ Mob), unânime | Reforça a tese geral do TCC (substituir o sistema atual) |

---

## 2. Lacunas **dentro do escopo atual** — candidatas diretas a novo RF/HU

Nenhuma delas esbarra em RN12 (exclusões de escopo). Todas seriam extensões naturais de HUs existentes.

### 2.1 Reagendamento de entrega — ✅ promovido em 2026-10-22 (RF22, HU29)
- **Evidência:** Diagnóstico Q31 — única funcionalidade citada como a que traria maior impacto (**"Reagendamento de entrega"**, 100% dos votos, entre 8 opções). Reforçado por Reclame Aqui #2 e #4: entregas feitas às 22h/24h apesar do passageiro ter avisado indisponibilidade — sinal de que hoje não há como o motorista/BDO registrar uma tentativa futura combinada.
- **Gap:** RF07/HU07 cobre "ocorrência de não entrega" (reabre o BDO), mas não existe um fluxo de **reagendar para uma janela específica** — hoje uma tentativa falha só volta ao início do ciclo (RD05), sem data/hora combinada.
- **Proposta:** novo tipo de ocorrência "reagendado" (usa a extensibilidade já prevista em RD07/RI10 — catálogo configurável por tenant) que carrega uma data/janela de reagendamento, em vez de reabrir o BDO "genericamente".

### 2.2 Qualidade dos dados do BDO na origem — ✅ promovido em 2026-10-22 (RN15, RI16, HU28)
- **Evidência:** Entregadores Q8 — **endereço incompleto (100%)** e **telefone do passageiro errado (66,7%)** são os dados que mais faltam ao sair para a rota.
- **Gap:** RI01 exige conferência do OCR, mas não há regra hoje que **bloqueie ou sinalize** BDO com endereço/telefone incompletos antes da autoatribuição (RF02/HU02).
- **Proposta:** adicionar validação de completude (endereço, telefone) na tela de conferência do OCR (RI01), com alerta explícito — não necessariamente bloqueio, já que a bagagem ainda precisa ser processada.

### 2.3 Visão consolidada das entregas do dia — ✅ promovido em 2026-09-09
- **Evidência:** Entregadores Q33 — "**ver todas as entregas do dia**" foi um dos itens mais citados (66,7%) entre o que ajudaria no dia a dia. Reforçado pela análise do fluxograma do ATIVMOB (`evidencias/analise-fluxograma-ativmob.md` §2), que mostra esse painel como a estrutura organizadora de todo o ciclo de trabalho do motorista no app atual.
- **Gap:** HU02 (autoatribuir) trata da entrega individualmente; não havia HU de painel/lista do dia para o motorista.
- **Resolvido:** RF18, RD15, RI13 e `HUs/motorista/HU19-visualizar-painel-entregas-dia.md` — visão agregada das entregas já autoatribuídas (RF02), com contador de pendentes e retorno automático à lista após cada baixa. Sem otimização automática de ordem entre paradas, para não conflitar com RN12. Ciclo spec-kit completo (`spec.md` → `tasks.md`) ainda não gerado.

### 2.4 Botão de emergência / segurança do motorista — ✅ promovido em 2026-10-22 (RF23, RD16, RI18, HU30)
- **Evidência:** Entregadores Q30 (66,7% nota 5 — se sentem seguros, mas Q31 revela que **não sabem se o app tem recurso de emergência ou ele não existe**) e item "Botão de emergência" citado em Q33.
- **Gap:** nenhuma RF/HU trata de segurança pessoal do motorista em campo — apenas segurança de dados (RNF03/LGPD).
- **Nota de escopo:** isso é diferente de "atendimento ao passageiro" (RN12) — é um recurso motorista→backoffice/emergência, portanto **não conflita** com a exclusão de escopo.
- **Proposta:** avaliar como HU de motorista de baixa complexidade (ex.: botão que registra localização + timestamp e aciona notificação ao administrador do tenant).

### 2.5 Código de confirmação como alternativa à assinatura no POD — ⏸ adiado em 2026-10-22
- **Evidência:** Entregadores Q36 (resposta aberta): *"Ter um local para colocar o código de segurança que o cliente informa"*. Reforçado por Reclame Aqui #1 (bagagem entregue à pessoa errada, sem conseguir provar/reverter).
- **Gap:** RD06/RF06 define o POD como foto do documento assinado + identificação do recebedor. Não existe hoje um mecanismo de **código informado pelo passageiro** como evidência adicional (reduziria disputas como a do caso #1).
- **Proposta:** campo opcional de "código de confirmação" no POD, configurável por tenant (mesma lógica de RI10 — campos obrigatórios variam por tenant). **Atenção:** gerar/enviar esse código ao passageiro esbarraria em RN12 se feito pelo motorista/app — teria que ser um processo do backoffice/companhia aérea, fora do app do motorista, que apenas *recebe* o código já combinado por outro canal.

### 2.6 Relatório de SLA por cliente (visão do administrador do tenant) — ⏸ adiado em 2026-10-22
- **Evidência:** Diagnóstico Q19 — hoje só é possível extrair relatório de SLA por cliente "manualmente" ou "com esforço" (segundo as opções, resultado não identificado no PDF, mas a pergunta em si expõe uma dor real dado o contexto de Q9=5 e Q20, que mede tempo gasto consolidando dados manualmente).
- **Gap:** HU12/HU13 cobrem fechamento financeiro quinzenal com identidade visual, mas não um relatório de **cumprimento de SLA por cliente/companhia aérea** (% dentro do prazo, glosas).
- **Proposta:** nova HU de administrador do tenant — "gerar relatório de SLA por cliente", reaproveitando RD05 (ciclo de vida da entrega) para calcular prazo combinado x prazo real.

### 2.7 Ocorrência de conduta do motorista (uso interno, administrador) — ⏸ adiado em 2026-10-22
- **Evidência:** Reclame Aqui #2, #3, #4 — reclamações de comportamento agressivo/inadequado do entregador (batendo no portão à noite, tom ríspido, horário fora do combinado).
- **Gap:** não há hoje, em nenhuma HU de administrador, um jeito de **registrar uma ocorrência de conduta** vinculada a um motorista (separado da ocorrência de não entrega, que é sobre a bagagem).
- **Proposta:** nova HU de administrador do tenant — registrar/consultar ocorrências de conduta por motorista, alimentando decisões de desligamento/treinamento. Não conflita com RN12 pois é fluxo interno tenant→motorista, não app do passageiro.

### 2.8 Estabilidade e consumo de bateria como requisito não funcional explícito — ✅ promovido em 2026-10-22 (RNF11)
- **Evidência:** Entregadores Q27 — "trava ou fecha sozinho" (66,7%) e "gasta muita bateria" (66,7%) são as duas queixas mais citadas sobre o app atual.
- **Gap:** RNF04 fala de "mínimo de toques", mas não existe um RNF de **estabilidade** (taxa de crash) nem de **eficiência energética**. Como o novo sistema é PWA (RI04), isso é especialmente relevante.
- **Proposta:** novo RNF — meta de estabilidade (ex.: sem crash observável nas operações críticas: captura de BDO, POD, sincronização offline) e uso comedido de GPS/câmera para não esgotar bateria em jornadas longas.

---

## 3. Achados que esbarravam em **RN12** (exclusões de escopo)

> **Atualização de 2026-09-08:** a administração/product owner decidiu, para o item de mensageria, remover a exclusão "atendimento ao passageiro final" da RN12 (mantendo as outras cinco exclusões) e seguir com a implementação — ver `sessao/2026-09-08.md`, RF17/RD14/RI12 e `HUs/motorista/HU18-trocar-mensagens-passageiro.md`. A avaliação/decisão descrita abaixo é o registro do raciocínio que levou a essa mudança; os outros dois pedidos da tabela (avaliação do motorista pelo passageiro) seguem fora de escopo, pois não foram pedidos.

RN12 exclui explicitamente **"atendimento ao passageiro final"** do escopo do sistema. Vários pedidos das duas pesquisas caem exatamente aí:

| Pedido | Evidência | Por que esbarra em RN12 |
|---|---|---|
| Avisar o passageiro automaticamente | Entregadores Q33 (66,7%) | Notificação automática ao passageiro = atendimento ao passageiro final |
| Falar com o passageiro pelo app (chat/ligação) | Entregadores Q33 (66,7%) e Q36 (resposta aberta) | Canal de comunicação direto com passageiro = atendimento ao passageiro final |
| Avaliar o motorista (nota do passageiro) | Entregadores Q36 (resposta aberta) | Requer interface voltada ao passageiro |
| Uso de WhatsApp/telefone pessoal para resolver algo da entrega, nota 5/5 de frequência | Entregadores Q16 | É sintoma do problema, não a solução — a solução formal (canal in-app) é que esbarra em RN12 |

**Recomendação:** não implementar como está. Mas isso é um sinal forte o bastante (reforçado pelas 4 reclamações do Reclame Aqui sobre comunicação/horário com o passageiro) para eu sugerir que vocês, como decisão de produto — não técnica —, revisitem conscientemente o RN12 na próxima sessão de trabalho, especificamente quanto a notificação automática de horário estimado de entrega. Hoje o RN12 provavelmente foi escrito pensando em "call center completo", não em "aviso automático de status" — vale confirmar a intenção original antes de manter a exclusão como está.

---

## 4. Resumo — o que dá para levar para `requisitos/` e `HUs/` já

Dentro do escopo atual (seção 2), oito oportunidades novas, sem qualquer conflito com RN12:

1. ~~Reagendamento de entrega (2.1)~~ — resolvido em 2026-10-22 (RF22/RD07/RI17/HU29)
2. ~~Validação de completude do BDO na conferência (2.2)~~ — resolvido em 2026-10-22 (RN15/RI16/HU28), avaliada sobre o próprio BDO porque a via por e-mail (RF21) não passa pela conferência
3. ~~Lista/painel de entregas do dia (2.3)~~ — resolvido em 2026-09-09 (RF18/RD15/RI13/HU19)
4. ~~Botão de emergência do motorista (2.4)~~ — resolvido em 2026-10-22 (RF23/RD16/RI18/HU30)
5. Código de confirmação no POD (2.5) — **adiado** em 2026-10-22, por decisão da administração/product owner
6. Relatório de SLA por cliente (2.6) — **adiado** em 2026-10-22, por decisão da administração/product owner
7. Registro de ocorrência de conduta do motorista (2.7) — **adiado** em 2026-10-22, por decisão da administração/product owner
8. ~~RNF de estabilidade/consumo de bateria (2.8)~~ — resolvido em 2026-10-22 (RNF11)

**Pontos em aberto para quando os adiados forem retomados** (ver `sessao/2026-10-22.md`):
- 2.5: com a revisão da RN12 (2026-09-08), o próprio sistema pode gerar o código e enviá-lo ao passageiro pelo canal da HU18 — a nota de escopo do item 2.5 acima foi escrita antes dessa revisão. Decidir entre o motorista só digitar o código informado (prova fraca) ou o sistema gerar e conferir.
- 2.6: hoje o sistema não guarda prazo combinado; antes do relatório é preciso definir o SLA (por companhia aérea? por base?), a partir de quando conta e o que é glosa.
- 2.7: envolve dados pessoais do motorista (RNF03/LGPD) — definir quem acessa e por quanto tempo o registro é mantido.

A pauta de decisão sobre RN12 (seção 3) já foi resolvida em 2026-09-08 para o item de mensageria/notificação automática de status — ver RF17, RD14, RI12 e HU18.

**Próximo passo sugerido:** confirmar com você quais desses oito itens entram como novas RF/RN/RD/RI numeradas (seguindo a mesma convenção dos documentos existentes) e como novas HUs — só então gerar o ciclo spec-kit completo (`spec.md` → `tasks.md`) de cada uma, como já foi feito para HU01–HU17.
