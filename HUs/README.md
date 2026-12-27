# Histórias de Usuário (HUs)

Histórias de usuário do sistema **Milebag**, derivadas dos requisitos funcionais listados em `../requisitos/01-requisitos-funcionais.md`. Cada HU é um arquivo próprio e referencia o(s) requisito(s) funcional(is) de origem, com critérios de aceite que incorporam as regras de negócio (RN), de domínio (RD), de interface (RI) e os requisitos não funcionais (RNF) aplicáveis, definidos em `../requisitos/`.

Requisitos puramente automáticos ou de infraestrutura sem interação direta de um usuário (ex.: RF04 — congelamento da rota) foram incorporados como critério de aceite dentro da HU do fluxo que os dispara, em vez de constituírem uma HU própria.

## Estrutura

```
HUs/
├── motorista/
│   ├── HU01-capturar-bdo-por-fotografia.md
│   ├── HU02-autoatribuir-entrega.md
│   ├── HU03-calcular-e-escolher-rota.md
│   ├── HU04-iniciar-viagem-rota-congelada.md
│   ├── HU05-vincular-bagagem-carona.md
│   ├── HU06-registrar-comprovante-entrega.md
│   ├── HU07-registrar-ocorrencia-nao-entrega.md
│   ├── HU08-operar-offline-sincronizar.md
│   ├── HU17-conferir-corrigir-relatorio-quinzenal.md
│   ├── HU18-trocar-mensagens-passageiro.md
│   ├── HU19-visualizar-painel-entregas-dia.md
│   ├── HU20-registrar-marcos-progresso-entrega.md
│   ├── HU21-ligar-diretamente-passageiro.md
│   ├── HU28-sinalizar-dados-incompletos-bdo.md
│   ├── HU29-reagendar-entrega.md
│   ├── HU30-acionar-alerta-emergencia.md
│   ├── HU31-acompanhar-bagagem.md
│   └── HU32-aviso-bdo-novo.md
├── administrador-tenant/
│   ├── HU09-configurar-tabelas-tarifa.md
│   ├── HU10-cadastrar-pracas-pedagio.md
│   ├── HU11-parametrizar-configuracoes-tenant.md
│   ├── HU12-gerar-fechamento-quinzenal.md
│   └── HU13-emitir-relatorios-identidade-visual.md
├── visitante/
│   └── HU38-pagina-institucional.md
├── companhia-aerea/
│   ├── HU34-registrar-bagagem-com-etiqueta.md
│   ├── HU35-registrar-bagagem-sem-etiqueta.md
│   ├── HU36-consultar-bagagens-encontradas.md
│   └── HU37-encaminhar-bagagem-para-entrega.md
└── administrador-plataforma/
    ├── HU14-cadastrar-empresa-assinante.md
    ├── HU15-convidar-primeiro-administrador-tenant.md
    ├── HU16-gerenciar-planos-assinatura.md
    └── HU33-cadastrar-companhias-aereas.md
```

## Formato

Cada HU segue o formato:

> **Como** \<persona\>,
> **eu quero** \<ação\>,
> **para que** \<benefício\>.

seguido de **Requisito(s) relacionado(s)** e **Critérios de aceite**.

## Índice

| HU | Título | Persona | Requisito(s) | Arquivo |
|---|---|---|---|---|
| HU01 | Capturar o BDO por fotografia (via de contingência) | Motorista | RF01 | `motorista/HU01-capturar-bdo-por-fotografia.md` |
| HU02 | Autoatribuir a entrega | Motorista | RF02, RF21 | `motorista/HU02-autoatribuir-entrega.md` |
| HU03 | Calcular e recalcular a rota da entrega | Motorista | RF03, RD04, RN14 | `motorista/HU03-calcular-e-escolher-rota.md` |
| HU04 | Iniciar a viagem e registrar o trajeto real | Motorista | RF03, RF04, RD04, RN02, RN14 | `motorista/HU04-iniciar-viagem-rota-congelada.md` |
| HU05 | Vincular bagagem carona à entrega | Motorista | RF05 | `motorista/HU05-vincular-bagagem-carona.md` |
| HU06 | Registrar o comprovante de entrega | Motorista | RF06 | `motorista/HU06-registrar-comprovante-entrega.md` |
| HU07 | Registrar ocorrência de não entrega | Motorista | RF07 | `motorista/HU07-registrar-ocorrencia-nao-entrega.md` |
| HU08 | Operar offline e sincronizar automaticamente | Motorista | RF14, RNF02 | `motorista/HU08-operar-offline-sincronizar.md` |
| HU09 | Configurar tabelas de tarifa | Administrador do tenant | RF08 | `administrador-tenant/HU09-configurar-tabelas-tarifa.md` |
| HU10 | Cadastrar praças de pedágio | Administrador do tenant | RF11 | `administrador-tenant/HU10-cadastrar-pracas-pedagio.md` |
| HU11 | Parametrizar configurações do tenant | Administrador do tenant | RF13, RN14 | `administrador-tenant/HU11-parametrizar-configuracoes-tenant.md` |
| HU12 | Gerar o fechamento quinzenal | Administrador do tenant | RF09 | `administrador-tenant/HU12-gerar-fechamento-quinzenal.md` |
| HU13 | Emitir relatórios com identidade visual do tenant | Administrador do tenant | RF15 | `administrador-tenant/HU13-emitir-relatorios-identidade-visual.md` |
| HU14 | Cadastrar empresa assinante (tenant) | Administrador da plataforma | RF10 | `administrador-plataforma/HU14-cadastrar-empresa-assinante.md` |
| HU15 | Convidar o primeiro administrador do tenant | Administrador da plataforma | RF10 | `administrador-plataforma/HU15-convidar-primeiro-administrador-tenant.md` |
| HU16 | Gerenciar planos de assinatura | Administrador da plataforma | RF12 | `administrador-plataforma/HU16-gerenciar-planos-assinatura.md` |
| HU17 | Conferir e corrigir meu relatório quinzenal | Motorista | RF16, RN13 | `motorista/HU17-conferir-corrigir-relatorio-quinzenal.md` |
| HU18 | Trocar mensagens com o passageiro | Motorista | RF17, RD02, RD14, RI12 | `motorista/HU18-trocar-mensagens-passageiro.md` |
| HU19 | Visualizar o painel de entregas do dia | Motorista | RF18, RD15, RI13, RF21 | `motorista/HU19-visualizar-painel-entregas-dia.md` |
| HU20 | Registrar marcos de progresso da entrega em campo | Motorista | RF19, RD05, RI14 | `motorista/HU20-registrar-marcos-progresso-entrega.md` |
| HU21 | Ligar diretamente para o passageiro | Motorista | RF20, RD02, RI15 | `motorista/HU21-ligar-diretamente-passageiro.md` |
| HU28 | Ver quando o BDO está com endereço ou telefone incompleto | Motorista | RN15, RI16 | `motorista/HU28-sinalizar-dados-incompletos-bdo.md` |
| HU29 | Reagendar a entrega com o passageiro | Motorista | RF22, RD07, RI17 | `motorista/HU29-reagendar-entrega.md` |
| HU30 | Acionar alerta de emergência | Motorista / Administrador do tenant | RF23, RD16, RI18 | `motorista/HU30-acionar-alerta-emergencia.md` |
| HU31 | Acompanhar a bagagem em tempo real | Passageiro / Motorista / Administrador do tenant | RF24, RN16, RD17, RI19 | `motorista/HU31-acompanhar-bagagem.md` |
| HU32 | Ser avisado com som quando chega uma bagagem nova | Motorista | RF25, RD18, RI20 | `motorista/HU32-aviso-bdo-novo.md` |
| HU33 | Cadastrar companhias aéreas e seus funcionários | Administrador da plataforma / Administrador da companhia aérea | RF26, RD19 | `administrador-plataforma/HU33-cadastrar-companhias-aereas.md` |
| HU34 | Registrar bagagem encontrada pela foto da etiqueta | Funcionário da companhia aérea | RF27, RD20, RI21 | `companhia-aerea/HU34-registrar-bagagem-com-etiqueta.md` |
| HU35 | Registrar bagagem encontrada sem etiqueta | Funcionário da companhia aérea | RF28, RD20, RD21, RI22 | `companhia-aerea/HU35-registrar-bagagem-sem-etiqueta.md` |
| HU36 | Consultar bagagens encontradas, emitir a ficha e buscar a etiqueta no país | Administrador / Funcionário da companhia aérea | RF29, RD20, RD21, RD22, RI23 | `companhia-aerea/HU36-consultar-bagagens-encontradas.md` |
| HU37 | Encaminhar a bagagem encontrada para entrega | Administrador / Funcionário da companhia aérea / Administrador da plataforma | RF30, RD23, RI24 | `companhia-aerea/HU37-encaminhar-bagagem-para-entrega.md` |
| HU38 | Conhecer o Milebag e pedir uma demonstração | Visitante (empresa de entrega / companhia aérea) | RF31, RI25 | `visitante/HU38-pagina-institucional.md` |
| HU40 | Conferir a etiqueta na troca de custódia e relatório de conformidade (parte A) | Motorista / Administrador do tenant / Companhia aérea | RF34, RD26, RI27, RF30, RD20, RD23 | `companhia-aerea/HU40-conferir-etiqueta-e-relatorio-conformidade.md` |
