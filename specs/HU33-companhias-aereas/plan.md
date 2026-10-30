# Implementation Plan: HU33 — Cadastrar companhias aéreas e seus funcionários

**Branch**: `feature/HU33-companhias-aereas` (mile_bag_api, mile_bag_app, mile_bag_documentacao) | **Spec**: `spec.md`

## API (`mile_bag_api`)

| Peça | O que faz |
|---|---|
| `V40__companhia_aerea.sql` | `tenant.tipo` (com `CHECK`) e `tenant.codigo_iata` (índice único parcial entre companhias) |
| `Tenant`, `TipoTenant` | Tipo e código IATA; construtor de companhia |
| `Papeis` | `ADMINISTRADOR_COMPANHIA`, `FUNCIONARIO_COMPANHIA` |
| `TenantService.cadastrarCompanhia` / `listarCompanhias` | Sem plano e sem motivos de ocorrência padrão; mesmo convite |
| `ConviteAdministradorService` | Papel do administrador conforme o tipo do tenant; "já tem administrador ativo" vale para os dois papéis |
| `CadastroContasService` (abstrata) | As regras hoje em `MotoristaService` (criar, lote, login, ativo, senha, nome), parametrizadas por papel e rótulo |
| `MotoristaService`, `FuncionarioCompanhiaService` | Especializações (papel + rótulo); `MotoristaService.listar()` continua igual para quem já usa |
| `CompanhiaAereaController`, `FuncionarioCompanhiaController` | Contrato em `contracts/companhias-api.md` |
| `SecurityConfig` | `/plataforma/companhias-aereas/**` plataforma; `/companhia/funcionarios/**` administrador da companhia; rotas de motorista e das empresas restritas aos papéis delas |
| `DevUsuariosSeeder` | `companhia-dev` (`ZZ`) com `companhia` e `funcionario` |

## App (`mile_bag_app`)

| Peça | O que faz |
|---|---|
| `shared/components/contas/CadastroContas` (+ lote) | A tela de motoristas, parametrizada por serviço e textos |
| `back-office/motoristas` | Passa a usar `CadastroContas` |
| `back-office/companhias-aereas` | Lista e cadastro na plataforma; item "Companhias aéreas" no menu |
| `companhia/funcionarios` | `CadastroContas` com o serviço e os textos de funcionários |
| `companhia/inicio` | Início do funcionário (nome, "Sair"; registro de bagagens na HU34) |
| `App.tsx`, `RequireAuth`, `Login` | Rotas `/companhia/*` por papel; destino do login por papel |
| Textos pt/es/en | Companhias, funcionários, menu da companhia |

## Testes

- API: `CompanhiaAereaTest` (cadastro, IATA repetido/inválido, lista), `FuncionarioCompanhiaServiceTest` (papel certo, 404 para motorista), testes existentes de motoristas sem regressão, convite com papel do tipo.
- Homologação: plataforma cadastra companhia; `companhia` cadastra funcionários (um e em lote); `funcionario` entra e cai no início; bloqueios cruzados (403) entre perfis.
