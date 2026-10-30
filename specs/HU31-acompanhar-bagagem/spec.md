# Feature Specification: HU31 — Acompanhar a bagagem em tempo real

**Feature Branch**: `feature/HU31-acompanhar-bagagem`

**Created**: 2026-10-28

**Status**: Implementada

**Origem**: sessão de trabalho de 2026-10-28, a pedido da administração/product owner. HU em `../../HUs/motorista/HU31-acompanhar-bagagem.md`. Requisitos: RF24, RN16, RD17, RI19.

## User Scenarios & Testing

### User Story 1 - O passageiro recebe o link ao iniciar a viagem (Priority: P1)

1. **Given** uma entrega com e-mail do passageiro no BDO, **When** o motorista inicia a viagem, **Then** é criado um link de acompanhamento daquela tentativa e o aviso automático "O motorista iniciou o trajeto de sua entrega (BDO X)." passa a terminar com "Acompanhe sua bagagem: <url-publica>/acompanhar/<token>", no e-mail e, havendo vínculo com o Telegram (HU18), também no Telegram.
2. **Given** a mesma viagem, **Then** cada administrador ativo do tenant cujo login é um e-mail recebe "[Milebag] Viagem iniciada: BDO X", com o link; falha no envio não impede o início da viagem.
3. **Given** um BDO sem e-mail do passageiro, **When** a viagem é iniciada, **Then** o link é criado e enviado só aos administradores.
4. **Given** uma viagem iniciada offline (HU08), **When** ela sincroniza, **Then** o link é criado e enviado nesse momento.

### User Story 2 - O passageiro acompanha a posição (Priority: P1)

1. **Given** um link de tentativa em andamento, **When** é aberto (sem login), **Then** a página mostra a empresa (nome e, quando houver, logotipo — HU13), o BDO, a etapa (viagem iniciada / a caminho / no endereço — HU20), o mapa com o destino e a posição atual do motorista, e "Atualizado às HH:MM".
2. **Given** a página aberta, **Then** ela consulta a API a cada 15 s enquanto estiver visível.
3. **Given** a última posição com mais de 2 minutos (ou nenhuma ainda), **Then** a página avisa "Sem atualização da posição há N min" (ou "Aguardando a primeira posição do motorista"), sem esconder o mapa.
4. **Given** um código inexistente ou malformado, **Then** a página mostra "Link de acompanhamento inválido" (**404** da API).

### User Story 3 - O app do motorista compartilha a posição (Priority: P1)

1. **Given** o motorista com viagem em andamento e o app visível em qualquer tela, **Then** o app lê o GPS e envia a posição a cada 15 s; a API guarda só a última, na tentativa em andamento.
2. **Given** o app minimizado ou com a tela apagada, **Then** nada é enviado (RNF11); ao voltar, envia na hora.
3. **Given** o aparelho sem conexão ou sem permissão de localização, **Then** a posição não é enviada nem enfileirada (posição antiga não serve ao passageiro); a viagem segue normalmente.
4. **Given** o motorista sem viagem em andamento, **Then** a API responde `rastreando = false` e o app para de ler o GPS até iniciar outra viagem.

### User Story 4 - A tentativa termina (Priority: P1)

1. **Given** o comprovante registrado (HU06), **Then** a página mostra "Entregue" e não mostra mais posição nem mapa do motorista.
2. **Given** uma ocorrência (HU07), **Then** a página mostra "Não foi possível entregar nesta tentativa" e, se reagendada (HU29), a nova janela.
3. **Given** a tentativa encerrada, **Then** a posição guardada é apagada (RN16).
4. **Given** a entrega reaberta e iniciada de novo, **Then** um link novo é criado e enviado; o anterior continua mostrando o resultado da tentativa dele.

### Edge Cases

- Dois motoristas não compartilham tentativa: a posição recebida só atualiza a tentativa em andamento **do próprio motorista**.
- Coordenadas fora do globo → **400**.
- O app só aceita do navegador uma leitura de GPS com menos de 15 s; senão o passageiro veria o motorista parado.
- O link não expõe outros dados do tenant: a resposta pública é montada só a partir da tentativa do código (RNF01).
- A página nunca mostra telefone, e-mail ou nome do motorista.

## Requirements

- **FR-001**: V38 — tabela `link_acompanhamento` (código aleatório como chave, `tenant_id`, `trajeto_id` único, `entrega_id`, `criado_em`), **sem RLS**, como `convite_administrador` (HU15): a rota pública não tem tenant no JWT; o código só serve para descobrir o tenant e a tentativa, e a leitura dos demais dados segue com RLS sob o `TenantContext` desse tenant.
- **FR-002**: V38 — colunas `posicao_latitude`, `posicao_longitude` e `posicao_registrada_em` em `trajeto` (RD17), com `CHECK` de coordenadas; zeradas ao encerrar a tentativa.
- **FR-003**: `ViagemService.iniciarViagem` cria o link (`AcompanhamentoViagem`) antes de disparar o aviso `VIAGEM_INICIADA`; `MensagemService` acrescenta o link ao texto desse evento; `AcompanhamentoViagem` avisa os administradores por e-mail (mesmo padrão de `NotificadorEmergencia`, HU30).
- **FR-004**: `POST /api/v1/motorista/posicao` (motorista) e `GET /api/v1/acompanhamento/{codigo}` (público) — contrato em `contracts/acompanhamento-api.md`; perfis em `SecurityConfig`.
- **FR-005**: app — hook compartilhado de envio da posição no layout do motorista (`TelaMotorista`), ativo só com viagem em andamento e app visível (`useIntervaloEmPrimeiroPlano`); feature pública `features/acompanhamento` com a rota `/acompanhar/:codigo`, textos nos três idiomas.

## Assumptions

- O intervalo de 15 s (envio e consulta) é parâmetro da implementação, não de requisito.
- Previsão de chegada não é exibida: exigiria recalcular a rota a cada posição (custo no motor de rotas e fora do escopo — RN12).
- O traçado da rota escolhida não é persistido hoje (HU03 só devolve o traçado na proposta); a página mostra posição e destino, sem a linha da rota.
- Com o app em segundo plano o navegador não entrega GPS a uma aplicação web; rastreio com a tela apagada exigiria aplicativo nativo (fora do escopo).
