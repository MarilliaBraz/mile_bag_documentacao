# Tasks: HU35 — Registrar bagagem encontrada sem etiqueta

- [x] T001 `V43__bagagem_sem_etiqueta.sql` e enums da descrição
- [x] T002 `CorPredominante`
- [x] T003 Serviço e controller: ler sem etiqueta, registrar com SID, QR
- [x] T004 Testes da API
- [x] T005 App: captura e descrição, etiqueta para imprimir, início; textos pt/es/en
- [x] T006 Validação na homologação: foto de mala vermelha com GPS na foto (cor sugerida Vermelha, GRU a 192 m), descrição por toques, registro com `SID-GRU-2026-000002`, QR, impressão só da etiqueta, recentes reabrindo a etiqueta; sem localização a cor é sugerida e o aeroporto fica por escolher; 409 para a confirmação de etiqueta numa bagagem sem etiqueta e para descartar registrada, 400 para opção inválida, 404 para QR de rascunho, de bagagem com etiqueta e de outra companhia, 403 para o motorista. A validação revelou que o aeroporto sugerido não aparecia escolhido quando a lista chegava depois: corrigido no app.
- [ ] T007 (pendente) Validar com bagagens reais e impressão no celular
