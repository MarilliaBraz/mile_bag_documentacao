# HU01 — Capturar o BDO por fotografia (via de contingência)

> **Substituída em 21/11/2026 (CR-08).** A captura do BDO por fotografia foi removida do sistema. O BDO entra pelo e-mail (RF21) ou é incluído pela empresa no painel, colando o telex do WorldTracer ou digitando (API PR #32, app PR #46, migração V49). Os BDOs capturados antes ficam no histórico. Registro da mudança: `Gestão de configuração e mudanças/solicitacoes-de-mudanca.md`, fora deste repositório.

**Persona:** Motorista

**Como** motorista,
**eu quero** fotografar o BDO recebido da companhia aérea quando ele não tiver chegado automaticamente no sistema,
**para que** eu não fique parado em campo esperando uma falha do recebimento automático (RF21) ser corrigida.

**Requisito(s) relacionado(s):** RF01

**Critérios de aceite:**
- Devo poder fotografar um BDO a qualquer momento, mesmo sem saber se ele já chegou automaticamente por e-mail (RF21) — o sistema não me impede de capturar por engano um BDO que na verdade já existe.
- Ao fotografar o BDO, o sistema deve extrair automaticamente os campos do padrão WorldTracer por OCR.
- Antes de confirmar o registro, devo ver uma tela de conferência com os valores sugeridos pelo OCR, podendo corrigi-los (RI01, RN01) — esta conferência é exclusiva desta via; o BDO recebido automaticamente (RF21) não passa por ela.
- A imagem original do BDO deve ficar anexada ao registro como prova documental (RD02).
- O registro só é salvo após minha confirmação explícita na tela de conferência.

**Nota (2026-09-09):** esta HU deixou de ser a única via de entrada do BDO no sistema — passou a ser a via de contingência, usada quando o recebimento automático por e-mail (RF21) falha, atrasa, ou não reconhece o formato do e-mail recebido. Ver `evidencias/Projeto_de_software_-_ADS_com_TAP.md`, seções 1.2/1.4/2.1.
