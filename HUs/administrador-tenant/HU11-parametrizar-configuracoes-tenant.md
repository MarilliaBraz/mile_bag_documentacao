# HU11 — Parametrizar configurações do tenant

**Persona:** Administrador do tenant / Back-office

**Como** administrador do tenant,
**eu quero** configurar os motivos de ocorrência, os campos obrigatórios do formulário de baixa, as bases aeroportuárias, as companhias aéreas atendidas, a periodicidade do fechamento e o limiar de divergência de trajeto,
**para que** o sistema se adapte à forma como minha empresa opera, sem depender do fornecedor do sistema.

**Requisito(s) relacionado(s):** RF13, RN14

**Critérios de aceite:**
- Cada uma dessas configurações deve ser exclusiva do meu tenant, sem afetar ou ser afetada por outros tenants (RNF01).
- O catálogo de ocorrências configurado aqui deve ser o mesmo exibido ao motorista ao registrar uma ocorrência (RD07, HU07).
- Os campos obrigatórios configurados devem refletir-se na interface de baixa exibida ao motorista (RI10).
- Devo poder ajustar o limiar de divergência de trajeto (RN14) — padrão de 20% ou 3 km, o que for maior — para a realidade da minha operação (ex.: regiões com trajetos mais longos ou mais sujeitas a obras/trânsito). Enquanto eu não configurar um valor próprio, vale o padrão do sistema.
