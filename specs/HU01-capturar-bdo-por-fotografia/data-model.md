# Fase 1 — Modelo de Dados: HU01

**Feature**: [spec.md](./spec.md)

## Entidade: BDO

Representa o documento de origem de uma entrega. Entidade compartilhada com o fluxo de RF21 (recebimento automático por e-mail, ver `../HU02-autoatribuir-entrega/data-model.md`); esta HU só cria BDOs com `origem = FOTO_MANUAL`. Ver `../../requisitos/04-regras-dominio.md` (RD02).

| Campo | Descrição | Regra |
|---|---|---|
| id | Identificador único do BDO | — |
| tenantId | Tenant proprietário do registro | Obrigatório; isolamento RNF01 |
| origem | `FOTO_MANUAL` \| `EMAIL_AUTOMATICO` | Fixo em `FOTO_MANUAL` para todo BDO criado por esta HU |
| imagemOriginal | Referência à imagem fotografada | Obrigatória apenas quando `origem = FOTO_MANUAL`; preservada mesmo após conferência (FR-006) |
| camposExtraidos | Conjunto de campos extraídos por OCR (identificação do passageiro, endereço, voo/companhia aérea) | Preenchidos automaticamente; editáveis até a confirmação |
| statusConferencia | `pendente` \| `confirmado` | Para `origem = FOTO_MANUAL`, só transita para `confirmado` por ação explícita do motorista (RN01, FR-005). BDOs com `origem = EMAIL_AUTOMATICO` nascem diretamente como `confirmado` (RN01 não se aplica a eles — ver `../HU02-autoatribuir-entrega/data-model.md`). |
| dataCaptura | Data/hora da fotografia | — |

**Validações**:
- Não pode existir BDO com `origem = FOTO_MANUAL` e `statusConferencia = confirmado` sem todos os campos obrigatórios preenchidos (extraídos ou corrigidos manualmente).
- `imagemOriginal` é imutável após a criação do registro e obrigatória apenas para `origem = FOTO_MANUAL`.

**Relacionamentos**: um BDO confirmado é a origem de exatamente uma Entrega (ver `../HU02-autoatribuir-entrega/data-model.md` e o modelo consolidado em `../001-milebag-user-stories/data-model.md`, quando disponível).
