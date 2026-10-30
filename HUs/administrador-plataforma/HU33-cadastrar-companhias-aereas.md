# HU33 — Cadastrar companhias aéreas e seus funcionários

**Persona:** Administrador da plataforma (cadastra a companhia) e administrador da companhia aérea (cadastra os funcionários)

**Como** administrador da plataforma,
**eu quero** cadastrar as companhias aéreas e dar a cada uma um administrador que cadastre os próprios funcionários,
**para que** os funcionários das companhias possam registrar no Milebag as bagagens encontradas nos aeroportos, em vez de trocar fotos em grupos de WhatsApp.

**Requisito(s) relacionado(s):** RF26, RD19, RF10, RNF01

**Critérios de aceite:**
- Na plataforma, cadastro a companhia com nome, identificador de acesso e código IATA de duas letras; o código não pode repetir o de outra companhia.
- O primeiro administrador recebe o convite por e-mail, como nas empresas assinantes, e ao ativá-lo entra como administrador da companhia.
- A plataforma lista as companhias cadastradas com o código IATA.
- O administrador da companhia cadastra funcionários um a um ou em lote, altera nome e login, ativa e desativa e redefine a senha, com as mesmas regras do cadastro de motoristas.
- Funcionário desativado não entra mais e tem as sessões encerradas.
- Uma companhia não vê os funcionários de outra, nem os dados das empresas de entrega, e vice-versa (RNF01).
- Os perfis da companhia não acessam as funções das empresas de entrega (entregas, tarifas, motoristas etc.).
- O funcionário entra e cai na área da companhia; o registro de bagagens chega nas próximas HUs.
