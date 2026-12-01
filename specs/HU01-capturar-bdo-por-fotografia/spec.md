# Feature Specification: HU01 — Capturar o BDO por fotografia (via de contingência)

**Feature Branch**: `HU01-capturar-bdo-por-fotografia`

**Created**: 2026-08-20

**Updated**: 2026-09-09 — RF01 deixou de ser a única via de entrada do BDO; ver `../../evidencias/Projeto_de_software_-_ADS_com_TAP.md`, seções 1.2/1.4/2.1.

**Status**: Substituída em 21/11/2026 (CR-08)

> **Substituída em 21/11/2026 (CR-08).** A captura do BDO por fotografia foi removida do sistema. O BDO entra pelo e-mail (RF21) ou é incluído pela empresa no painel, colando o telex do WorldTracer ou digitando (API PR #32, app PR #46, migração V49). Os BDOs capturados antes ficam no histórico. Registro da mudança: `Gestão de configuração e mudanças/solicitacoes-de-mudanca.md`, fora deste repositório.

**Input**: HU de origem: `../../HUs/motorista/HU01-capturar-bdo-por-fotografia.md`

**Fontes**: `../../requisitos/01-requisitos-funcionais.md` (RF01, RF21), `../../requisitos/03-regras-negocio.md` (RN01, escopada a esta via), `../../requisitos/04-regras-dominio.md` (RD02), `../../requisitos/05-regras-interface.md` (RI01, escopada a esta via). Spec guarda-chuva: `../001-milebag-user-stories/spec.md`.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Capturar o BDO por fotografia quando o recebimento automático falhar (Priority: P1)

Como motorista, eu quero fotografar o BDO recebido da companhia aérea quando ele não tiver chegado automaticamente no sistema, para que eu não fique parado em campo esperando uma falha do recebimento automático (RF21) ser corrigida.

**Why this priority**: É a via de contingência de toda entrega — quando o recebimento automático por e-mail (RF21, ver `../HU02-autoatribuir-entrega/`) falha, atrasa ou não reconhece o formato do e-mail recebido, esta é a única forma de o motorista destravar o próprio trabalho sem depender de correção administrativa. Substitui a digitação manual, causa raiz do retrabalho e erro descritos no problema do projeto.

**Independent Test**: Pode ser testada isoladamente fotografando um BDO real e verificando que os campos extraídos aparecem corretamente na tela de conferência, sem depender de nenhuma outra HU.

**Acceptance Scenarios**:

1. **Given** que o motorista está autenticado e tem a câmera disponível, **When** ele fotografa um BDO, **Then** o sistema extrai automaticamente os campos do padrão WorldTracer e exibe uma tela de conferência com os valores sugeridos.
2. **Given** que a tela de conferência está exibindo os valores extraídos, **When** o motorista revisa e, se necessário, corrige algum campo, **Then** o registro só é salvo após a confirmação explícita do motorista — nunca automaticamente a partir do OCR.
3. **Given** que o BDO foi confirmado, **When** o registro é salvo, **Then** a imagem original fotografada fica anexada ao registro como prova documental, disponível para consulta posterior.

### Edge Cases

- O que acontece quando o OCR não consegue extrair um ou mais campos obrigatórios? O motorista deve poder preencher manualmente os campos faltantes na própria tela de conferência antes de confirmar.
- O que acontece quando a foto está ilegível (desfocada, mal enquadrada)? O sistema deve permitir refazer a foto antes de prosseguir para a extração.
- O que acontece quando o motorista desiste da conferência ou percebe que fotografou o documento errado? Ele descarta a captura (FR-005a) e fotografa de novo; nada fica salvo. Capturas pendentes abandonadas sem descarte não são apagadas automaticamente, porque as capturas offline (HU08) também ficam pendentes até a conferência; o painel lista as capturas pendentes do motorista ("Fotos de BDO para conferir") para ele retomar a conferência.
- O que acontece quando o motorista fotografa um BDO já capturado anteriormente (duplicidade)? O sistema deve sinalizar a possível duplicidade ao motorista antes de confirmar um novo registro — inclusive quando o BDO já existente foi recebido automaticamente por e-mail (RF21) e não por fotografia.
- O que acontece sem conexão com a internet? A captura e a tela de conferência devem funcionar normalmente, com o registro pendente de sincronização (tratado em HU08).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST permitir ao motorista capturar uma fotografia do BDO a partir do dispositivo.
- **FR-002**: O sistema MUST extrair automaticamente os campos do padrão WorldTracer a partir da fotografia capturada. Revisado em 2026-10-24: além dos rótulos curtos do WorldTracer (`PAX:`, `ADDR:`, `TAG:`...), MUST reconhecer os rótulos em português dos formulários das companhias (ex.: "Número do BDO", "Nome do passageiro", "Endereço de entrega", "Companhia aérea", "Etiqueta da bagagem"), sem diferenciar maiúsculas, acentos e cedilha. A mesma lista de rótulos vale para o telex recebido por e-mail (HU02).
- **FR-003**: O sistema MUST apresentar uma tela de conferência com os valores extraídos antes de qualquer gravação definitiva do registro.
- **FR-004**: O sistema MUST permitir a correção manual de qualquer campo extraído automaticamente, na tela de conferência.
- **FR-005**: O sistema MUST impedir a gravação do registro sem confirmação explícita do motorista na tela de conferência.
- **FR-005a**: Enquanto a conferência não for confirmada, o BDO fica com status de conferência pendente, não aparece para entrega nem conta no volume mensal do plano (HU16). O motorista MUST poder descartar essa captura na tela de conferência ("Descartar e fotografar de novo"), o que apaga o registro pendente e a imagem enviada. BDO já confirmado ou recebido por e-mail não pode ser descartado por esta via.
- **FR-006**: O sistema MUST anexar a imagem original da fotografia ao registro do BDO, preservada como prova documental.
- **FR-007**: O sistema MUST sinalizar ao motorista uma possível duplicidade quando o BDO fotografado já corresponder a um registro existente, inclusive um recebido automaticamente por e-mail (RF21).
- **FR-008**: O sistema MUST registrar o BDO criado por esta via com `origem = FOTO_MANUAL`, distinguindo-o dos BDOs recebidos automaticamente por e-mail (RF21, `origem = EMAIL_AUTOMATICO`, ver `../HU02-autoatribuir-entrega/spec.md`).

### Key Entities

- **BDO**: Documento de origem da entrega. Atributos: campos extraídos do padrão WorldTracer (identificação do passageiro, endereço de entrega, dados do voo/companhia aérea), imagem original anexada (obrigatória apenas nesta via), status de conferência (pendente/confirmado), origem (`FOTO_MANUAL` | `EMAIL_AUTOMATICO`). Entidade compartilhada com o fluxo de RF21 — ver `../HU02-autoatribuir-entrega/data-model.md` para o modelo consolidado.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A extração automática acerta, no mínimo, 90% dos campos obrigatórios do BDO em uma amostra de documentos reais.
- **SC-002**: Nenhum BDO é registrado no sistema sem passar pela tela de conferência.
- **SC-003**: O motorista consegue concluir a captura e a conferência de um BDO em menos tempo do que levaria para digitar manualmente os mesmos dados.

## Assumptions

- O dispositivo do motorista possui câmera com qualidade suficiente para permitir a extração automática dos campos.
- O layout do BDO fotografado segue o padrão de telex do WorldTracer descrito nas evidências do projeto ou um formulário em português com rótulos no formato "Rótulo: valor", um campo por linha (ver FR-002).
- A verificação de duplicidade (Edge Case) é feita por correspondência de campos-chave do BDO (ex. número do documento), não por comparação de imagem.
