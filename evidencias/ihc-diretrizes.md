# Diretrizes de IHC e Usabilidade — Milebag

Documento de regras de engenharia para agentes de código e para revisão humana.
Escopo: toda interface do Milebag (painel web e telas de operação em campo, ambos em React
com TypeScript, conforme seções 2.5 e 3.11 do projeto de software) e
todo contrato de API do Spring Boot que alimente essas interfaces.

**Como usar:** referencie este arquivo no `CLAUDE.md` do repositório com a linha
`@docs/ihc-diretrizes.md` ou mantenha-o em `docs/`. Ao gerar ou alterar qualquer
componente, formulário, rota, mensagem ou resposta de erro, aplique as regras abaixo
sem precisar de instrução adicional. Quando uma regra não puder ser cumprida, registre
o motivo no PR em vez de ignorá-la silenciosamente.

Base conceitual: heurísticas de Nielsen, ISO 9241 (usabilidade como eficácia, eficiência
e satisfação) e WCAG 2.1 nível AA.

---

## 0. Preencher antes do primeiro uso

Estes valores são do projeto e devem ser confirmados por Marillia. Enquanto estiverem
marcados como pendentes, o agente deve perguntar em vez de inventar.

- [ ] Perfis de usuário reais e o que cada um faz no sistema (ex.: operador de handling,
      entregador de última milha, gestor do tenant, administrador da plataforma).
- [ ] Nomes dos 10 estados da máquina de entrega, exatamente como aparecem para o usuário.
- [ ] Vocabulário oficial do domínio (glossário) — termo do setor × nome da entidade no banco.
- [ ] Tokens de design definitivos (cores, tipografia, espaçamento) e biblioteca de
      componentes adotada.
- [ ] Idiomas suportados e se há necessidade de i18n desde já.

---

## 1. Princípio que decide empates

O usuário do Milebag não está sentado numa mesa. Assuma sempre o cenário mais hostil:
pessoa em movimento, uma mão ocupada, sob pressão de tempo, luz forte na tela, aparelho
modesto e rede instável.

Quando houver conflito entre densidade de informação e clareza, **clareza vence**.
Quando houver conflito entre elegância visual e número de toques para concluir a tarefa,
**menos toques vence**. Simplicidade aqui significa organização clara da informação,
nunca remoção de funcionalidade.

---

## 2. Feedback: nenhuma operação assíncrona sem quatro estados

Toda chamada de rede, sem exceção, tem quatro estados tratados na UI:

1. **Carregando** — indicador visível em até 100 ms; acima de 1 s, mensagem que diz o que
   está acontecendo ("Enviando registro..."), não um spinner mudo.
2. **Sucesso** — confirmação explícita com o resultado ("Entrega registrada às 14h32"),
   não apenas o fechamento do modal.
3. **Erro** — ver seção 4.
4. **Vazio** — estado sem dados traz a próxima ação possível, não apenas "Nenhum
   resultado". Ex.: "Nenhuma bagagem atribuída a você hoje. Atualizar lista".

Regras de implementação:

- Botão que dispara ação assíncrona entra em estado desabilitado com indicador enquanto a
  requisição está em voo. Duplo envio nunca é responsabilidade do usuário evitar.
- Toda requisição de escrita disparada em campo carrega **chave de idempotência**
  (`Idempotency-Key`) gerada no cliente; o backend deve rejeitar a repetição retornando o
  resultado original. Sem isso, uma rede instável vira registro duplicado no banco.
- Mudança de estado da bagagem exibe o estado anterior e o novo na confirmação.
- Nunca use `alert()` ou `console.log` como feedback ao usuário.

## 3. Visibilidade do status do sistema

- O estado atual da bagagem e o estado da conexão são visíveis sem interação em qualquer
  tela operacional.
- Operação em fila por falta de rede é sinalizada de forma persistente: quantos registros
  aguardam envio e desde quando. Ao sincronizar, confirmar o que subiu.
- Processos com mais de uma etapa mostram em qual etapa o usuário está e quantas faltam.
- Status nunca é comunicado só por cor: sempre cor + rótulo textual ou ícone com rótulo.

## 4. Erros: prevenir primeiro, explicar depois

**Prevenção (heurística 5), na seguinte ordem:**

- Valide no cliente antes do envio, com feedback no campo, não só ao submeter.
- A interface só oferece transições de estado válidas. Se a bagagem não pode ir do estado
  A ao C, o botão não existe — não basta o backend recusar depois.
- Ação destrutiva ou irreversível exige confirmação que nomeia o que será afetado
  ("Cancelar a entrega #4821?"), nunca um "Tem certeza?" genérico.
- Prefira seleção a digitação livre em campo. Escanear, escolher em lista ou tocar em
  sugestão vem antes de digitar código manualmente.
- Validação do cliente e do servidor derivam da mesma regra de negócio; divergência entre
  as duas é bug, não detalhe.

**Recuperação (heurística 9) — contrato de mensagem de erro:**

Toda mensagem de erro exibida ao usuário responde a três perguntas, em linguagem comum,
sem código de stack e sem culpar o usuário:

1. O que aconteceu.
2. Por quê, quando for relevante.
3. O que fazer agora — com a ação disponível ali mesmo, quando possível.

Proibido: "Erro inesperado", "Falha na operação", "Erro 500", `Invalid input`, exceção
Java crua na tela.
Obrigatório, no padrão: "Não foi possível enviar o registro: sem conexão. Ele ficou salvo
no aparelho e será enviado automaticamente. [Tentar agora]".

No backend, respostas de erro seguem `application/problem+json` (RFC 7807) com um campo
de mensagem já pronta para exibição e um código estável para o front decidir a ação.
O front nunca concatena texto técnico vindo do servidor sem tratamento.

## 5. Consistência e padrões

- Uma ação, um nome, em todo o sistema. O botão que diz "Registrar entrega" produz a
  confirmação "Entrega registrada". O verbo não muda entre telas.
- Cores, espaçamentos, raios e tipografia vêm de tokens (CSS custom properties ou tema).
  Valor hexadecimal ou pixel solto em componente é rejeitado em revisão.
- Ações de mesma natureza têm o mesmo peso visual em qualquer tela: ação primária,
  secundária e destrutiva sempre com o mesmo tratamento.
- Antes de criar um componente novo, procure o equivalente existente na biblioteca.
  Variante de botão sob demanda é dívida de consistência.
- Consistência vale entre tenants: personalização de marca não pode alterar posição,
  rótulo ou comportamento de controles.

## 6. Linguagem e modelos mentais

- Rótulos usam o vocabulário do setor de handling e aviação que o usuário já domina —
  nunca o nome da entidade, da tabela ou do enum. `BAGGAGE_STATUS_IN_TRANSIT` aparece como
  "Em trânsito".
- Nada de jargão de implementação na interface: sem "payload", "tenant" (para o usuário
  final), "registro persistido", "token expirado" (diga "Sua sessão expirou. Entrar novamente").
- Ícones seguem convenções que o usuário já conhece; ícone sem rótulo só quando o
  significado for universal, e ainda assim com `aria-label`.
- Texto na voz ativa, em frases curtas, no infinitivo ou imperativo para ações.

## 7. Controle e liberdade

- Toda ação relevante tem caminho de volta: cancelar, desfazer ou corrigir.
- Cancelar nunca descarta silenciosamente o que foi preenchido; avise antes de perder dados.
- Formulário longo preserva o preenchimento em caso de erro de envio ou perda de conexão.
- Prefira desfazer (undo com janela de tempo) a diálogo de confirmação em ações reversíveis.

## 8. Navegação e arquitetura da informação

- Hierarquia explícita: o usuário sempre sabe onde está e como voltar. Rota da aplicação
  reflete a hierarquia e é compartilhável.
- Máximo de três níveis até qualquer funcionalidade operacional; tarefa de campo mais
  frequente acessível em um toque a partir da tela inicial.
- O botão de voltar do navegador e o gesto de voltar do sistema funcionam como o usuário
  espera, inclusive dentro de fluxos com etapas.
- Agrupe menus por tarefa do usuário, não por módulo do sistema nem por estrutura do banco.
- Estado de filtros, busca e paginação vive na URL, não só na memória do componente.

## 9. Acessibilidade — WCAG 2.1 AA como piso

Não negociável. Todo componente entregue cumpre:

- Contraste mínimo de 4.5:1 para texto normal e 3:1 para texto grande e para elementos de
  interface. Telas de campo devem ser legíveis sob luz solar — quando possível, ultrapasse
  o mínimo.
- Alvo de toque de no mínimo 44×44 px com espaçamento entre alvos adjacentes.
- Todo controle é operável por teclado, na ordem lógica, com foco visível (nunca
  `outline: none` sem substituto).
- Todo campo de formulário tem `<label>` associado. Placeholder não é rótulo.
- Erros e mudanças de status assíncronas são anunciados por `aria-live` para leitores de tela.
- Imagem informativa tem texto alternativo; imagem decorativa é ocultada da árvore de
  acessibilidade.
- Informação nunca depende exclusivamente de cor.
- Respeite `prefers-reduced-motion`: sem animação essencial à compreensão.
- Zoom até 200% sem perda de conteúdo ou função; layout responsivo sem rolagem horizontal.
- Estrutura semântica: cabeçalhos em ordem, `<button>` para ação e `<a>` para navegação,
  landmarks corretos. `<div>` clicável é rejeitado em revisão.

## 10. Desempenho como usabilidade

Lentidão é problema de experiência, não só de infraestrutura.

- Resposta visível a qualquer interação em até 100 ms, mesmo que seja só o estado de carga.
- Lista longa é paginada ou virtualizada; nunca carregue a operação inteira do tenant de uma vez.
- Telas de campo funcionam em 3G e em aparelho antigo: evite dependência pesada, imagem
  não otimizada e bundle inflado por biblioteca usada em um único componente.
- Prefira atualização otimista com reversão explícita em caso de falha nas ações
  frequentes de campo.

## 11. Flexibilidade: iniciante e experiente na mesma tela

- O caminho guiado é o padrão; atalhos existem para quem repete a tarefa dezenas de vezes
  ao dia (atalhos de teclado no painel, ações rápidas em lista, valores padrão inteligentes).
- Campos que o sistema já sabe vêm preenchidos, sempre editáveis.
- Não force o usuário experiente a passar por telas de confirmação em ações reversíveis
  de alta frequência.

## 12. Ajuda e documentação

- Ajuda contextual junto do campo que gera dúvida, não em página separada.
- Primeiro acesso de um tenant tem orientação de onboarding; ela é dispensável e não se
  repete.
- Texto de ajuda descreve como concluir a tarefa, com exemplo real do domínio.

---

## Definição de pronto — checklist de PR

Um PR de interface só é considerado pronto se todos os itens forem verdadeiros.
Mapeamento com as heurísticas entre parênteses.

- [ ] Toda operação assíncrona trata carregando, sucesso, erro e vazio (H1)
- [ ] Nenhuma mensagem exposta ao usuário é genérica ou técnica; toda mensagem de erro diz
      o que fazer agora (H9)
- [ ] Validação no cliente impede o erro previsível antes do envio (H5)
- [ ] Ação destrutiva tem confirmação que nomeia o alvo, ou desfazer (H3, H5)
- [ ] Escrita em campo é idempotente e tolera reenvio (H1, H5)
- [ ] Rótulos usam o vocabulário do usuário; nenhum termo de banco ou de código vazou (H2)
- [ ] Cores, espaçamento e tipografia vêm de tokens; nenhum valor solto (H4)
- [ ] Nomes de ação são idênticos aos de fluxos equivalentes já existentes (H4)
- [ ] Nenhuma informação depende apenas de memória do usuário entre telas (H6)
- [ ] Contraste, alvo de toque, foco visível, labels e semântica conferidos (WCAG AA)
- [ ] Navegável por teclado do início ao fim do fluxo
- [ ] Testado em viewport de 360 px de largura
- [ ] Testado com rede lenta e com rede caída
- [ ] Tela não ganhou elemento que não serve à tarefa (H8)
- [ ] Existe caminho de volta em cada etapa (H3)
- [ ] Texto de ajuda contextual onde o campo gera dúvida (H10)

## Critérios de aceite a incluir nas histórias

Ao gerar histórias ou tarefas, adicione automaticamente os critérios abaixo, adaptados ao
caso, em vez de deixá-los implícitos:

```
Dado que a rede está indisponível
Quando o operador registrar uma entrega
Então o registro é salvo localmente, o usuário é avisado de que ficará pendente
E o envio ocorre automaticamente ao restabelecer a conexão, sem duplicar o registro

Dado um campo obrigatório não preenchido
Quando o usuário tentar avançar
Então o erro é apontado no próprio campo, com o que fazer para corrigir
E o restante do preenchimento é preservado
```

## Métricas de usabilidade do produto

Derivadas dos componentes da ISO 9241; usar como indicadores e, se aplicável, como
resultado mensurável na documentação acadêmica.

| Componente | Métrica no Milebag |
|---|---|
| Facilidade de aprendizado | Tempo até o primeiro registro concluído por operador novo, sem ajuda |
| Eficiência de uso | Número de toques e tempo médio por registro de entrega |
| Memorização | Tempo da tarefa em usuário que ficou 30 dias sem usar |
| Baixa taxa de erros | Percentual de registros corrigidos ou cancelados após criação |
| Satisfação | Escala pós-tarefa aplicada separadamente a operador e a gestor do tenant |

## O que este documento não autoriza

- Remover funcionalidade em nome da simplicidade.
- Trocar o vocabulário do domínio por termos "mais bonitos" sem validar com o negócio.
- Introduzir biblioteca de componentes nova sem decisão registrada.
- Alterar contrato de API existente sem versionamento.
