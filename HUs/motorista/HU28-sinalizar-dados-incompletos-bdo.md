# HU28 — Ver quando o BDO está com endereço ou telefone incompleto

**Persona:** Motorista

**Como** motorista,
**eu quero** ser avisado, antes de assumir ou sair para uma entrega, de que o BDO está com o endereço sem número ou o telefone do passageiro ausente ou inválido,
**para que** eu confirme esses dados antes de pegar a estrada, em vez de descobrir a falta só na porta do passageiro.

**Requisito(s) relacionado(s):** RN15, RI16, RD02, RI01, RD15

**Critérios de aceite:**
- Na conferência do BDO capturado por fotografia (HU01), devo ver um aviso dizendo o que está incompleto (ex.: "Endereço sem número", "Telefone com número de dígitos inválido"), atualizado enquanto corrijo os campos.
- O aviso não me impede de confirmar o BDO (RN15).
- Na lista de BDOs disponíveis (HU19) e no detalhe da entrega, um BDO incompleto mostra o mesmo aviso — inclusive os BDOs recebidos por e-mail (RF21), que não passam pela conferência.
- O aviso não me impede de assumir nem de entregar.
- Um endereço com "S/N" conta como número informado.
