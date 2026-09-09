# Fase 0 — Pesquisa e Decisões Técnicas: HU02

**Feature**: [spec.md](./spec.md) | **Plano**: [plan.md](./plan.md)

Decisões de isolamento multi-tenant e propagação de identidade via JWT já registradas em [`../001-milebag-user-stories/research.md`](../001-milebag-user-stories/research.md) (seção 3).

**Ponto específico desta HU (padrão de implementação, não escolha de tecnologia)**: a unicidade do motorista responsável (FR-004 do spec desta HU) deve ser garantida por uma constraint no banco de dados (não apenas checagem em memória na aplicação), para evitar condição de corrida no cenário de dois motoristas autoatribuindo a mesma entrega quase simultaneamente (Edge Case do spec).

## Recebimento automático do BDO por e-mail (RF21)

### 1. Reaproveitar a infraestrutura de e-mail de HU18, em vez de criar uma nova

**Decision**: o listener de e-mail desta HU usa o mesmo servidor SMTP/IMAP self-hosted (Postfix + Dovecot) já decidido em HU18 (`../HU18-trocar-mensagens-passageiro/research.md`, seção 2), acrescentando uma caixa de entrada dedicada por tenant nesse mesmo servidor.

**Rationale**: HU18 já resolveu a mesma pergunta de fundo (e-mail self-hosted vs. provedor comercial) pela mesma razão de RNF08 (pilha livre e sem custo). Criar uma segunda infraestrutura de e-mail só para RF21 duplicaria esforço de operação sem nenhum ganho técnico — as duas via de e-mail (recebimento de BDO e mensageria com o passageiro) são independentes em conteúdo, mas idênticas em requisito de infraestrutura.

**Alternatives considered**: Provedor comercial de e-mail transacional com webhook de recebimento (ex.: SendGrid Inbound Parse) — descartado pela mesma razão já registrada em HU18: criaria uma segunda exceção a RNF08 sem necessidade, quando a alternativa livre já está disponível e provada.

### 2. Esquema de endereço: uma caixa por tenant, não uma por BDO

**Decision**: cada tenant recebe um único endereço de e-mail dedicado (ex.: `bdo-{tenantId}@recebimento.<domínio-da-plataforma>`), provisionado automaticamente no cadastro do tenant (HU14), para onde a companhia aérea (ou o sistema que ela usa para notificar a empresa terceirizada) já envia o telex do WorldTracer.

**Rationale**: diferente do esquema de HU18 (um `Reply-To` por *entrega*, porque ali a associação é com uma conversa específica já em andamento), aqui não existe entrega prévia à qual associar o e-mail — o e-mail é o próprio evento que *cria* a entrega. Um endereço por tenant é o nível de granularidade correto: identifica de forma inequívoca a qual tenant o BDO pertence (RNF01), sem exigir que a companhia aérea use um endereço diferente por remessa.

**Alternatives considered**: Um único endereço para toda a plataforma, com o tenant identificado a partir do conteúdo do e-mail — descartado por depender de o telex conter um identificador de tenant, o que não é garantido pelo formato do WorldTracer e criaria um vetor de erro (e-mail atribuído ao tenant errado).

### 3. Parsing de texto estruturado, sem OCR

**Decision**: o `BdoTelexParser` interpreta o corpo do e-mail como texto estruturado (o telex do WorldTracer, quando chega por e-mail, já é texto — não uma imagem escaneada), usando extração baseada em posição/padrão de campos fixos do formato WorldTracer, sem envolver o motor de OCR (Tesseract) usado em HU01.

**Rationale**: o problema resolvido aqui é diferente do de HU01 — lá, o documento existe apenas como imagem fotografada e precisa de reconhecimento óptico; aqui, o conteúdo já chega como texto. Usar OCR seria tecnicamente incorreto (aplicar reconhecimento de imagem a algo que já é texto) e desnecessariamente mais lento e propenso a erro do que um parser de texto.

**Alternatives considered**: Reaproveitar o pipeline de OCR de HU01 também para o e-mail (ex.: renderizando o texto como imagem antes de processar) — descartado por ser um desvio artificial sem benefício, já que o parser de texto é estritamente mais simples e mais confiável para este formato de entrada.

### 4. Falha de reconhecimento não bloqueia, cai para a via de contingência

**Decision**: quando o parser não reconhece o formato do e-mail ou não consegue extrair todos os campos obrigatórios, nenhum BDO é criado — o e-mail é sinalizado para tratamento manual, e o motorista continua podendo capturar aquele BDO por fotografia (HU01).

**Rationale**: como não existe tela de conferência para a via automática (RN01/RI01 não se aplicam a ela — decisão explícita da administração/product owner, ver `../../sessao/2026-09-09.md`), um registro parcial não poderia ser corrigido depois por ninguém; a única alternativa seguramente correta é não criar o registro automático e deixar a via de contingência (que tem conferência) assumir. Espelha exatamente o motivo de RF01 ter sido retitulada "via de contingência" — ela existe precisamente para cobrir esta falha.

**Alternatives considered**: Criar o BDO mesmo com campos ausentes e sinalizá-lo como "incompleto" para correção posterior por um administrador — descartado por introduzir um terceiro fluxo de correção (além da conferência do motorista em HU01) sem que a HU/persona responsável por essa correção estivesse definida, e por contrariar a decisão explícita de que a via automática não tem conferência.
