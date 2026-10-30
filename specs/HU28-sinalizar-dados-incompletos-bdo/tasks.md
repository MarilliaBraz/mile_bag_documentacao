# Tasks: HU28 — Ver quando o BDO está com endereço ou telefone incompleto

- [x] T001 `PendenciaContatoBdo` e `CompletudeContatoBdo` (business/bdo/model); `Bdo.pendenciasDeContato()`
- [x] T002 `pendenciasContato` em `BdoResponse`/`BdoMapper`, `ItemBdoDisponivelResponse` e `ItemPainelDetalheResponse`/`PainelEntregasMapper`
- [x] T003 Testes: `CompletudeContatoBdoTest` (6 casos: completo, DDI, sem número, S/N, ausentes, dígitos fora do formato) e 1 em `BdosDisponiveisServiceTest`
- [x] T004 Front-end: `shared/ui/AvisoContatoIncompleto.tsx`; aviso na conferência (`CapturaBdo`, regra local em `completudeContato.ts`), na lista de disponíveis e no detalhe da entrega
- [x] T005 Validação contra API e PostgreSQL reais (2026-10-22): três BDOs por e-mail; só o incompleto ("Rua das Acácias, Setor Oeste", sem telefone) mostrou os dois avisos na lista e no detalhe, e foi assumido normalmente
