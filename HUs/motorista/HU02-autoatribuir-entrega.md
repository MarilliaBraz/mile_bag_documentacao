# HU02 — Autoatribuir a entrega

**Persona:** Motorista

**Como** motorista,
**eu quero** atribuir a mim mesmo uma entrega a partir de um BDO disponível no sistema, seja um que acabei de fotografar ou um que já chegou automaticamente por e-mail,
**para que** eu assuma a responsabilidade pela entrega sem depender de distribuição manual pelo back-office, e sem precisar fotografar um documento que a empresa já recebeu digitalmente.

**Requisito(s) relacionado(s):** RF02, RF21

**Critérios de aceite:**
- A opção de autoatribuição deve estar disponível imediatamente após a confirmação do BDO na tela de conferência, quando eu tiver acabado de fotografar um (HU01).
- Devo também poder autoatribuir a mim mesmo qualquer BDO que já esteja no sistema e ainda sem motorista responsável — inclusive um recebido automaticamente por e-mail (RF21), que eu nunca fotografei — a partir da lista de BDOs disponíveis do painel (HU19).
- Ao autoatribuir um BDO recebido por e-mail, devo ver os mesmos dados que veria na tela de conferência de HU01 (passageiro, endereço, etiqueta de bagagem), mas sem precisar confirmar ou corrigir nada — esse BDO não passa pela conferência de HU01 (RN01 não se aplica a ele).
- Uma vez autoatribuída, a entrega passa a constar na minha lista de entregas em andamento (HU19), e some da lista de BDOs disponíveis para outros motoristas.

**Nota (2026-09-09):** critérios de aceite estendidos para cobrir a autoatribuição a partir de BDOs recebidos automaticamente por e-mail (RF21) — requisito puramente automático, sem interação direta de um usuário no momento do recebimento em si, por isso incorporado aqui como critério de aceite em vez de constituir uma HU própria (mesmo padrão já usado no projeto para RF04, ver `HUs/README.md`). Ver `evidencias/Projeto_de_software_-_ADS_com_TAP.md`, seções 1.2/1.4/2.1.
