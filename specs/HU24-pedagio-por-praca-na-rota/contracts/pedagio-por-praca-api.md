# Contrato de API: Pedágio por praça (HU24)

## `POST /api/v1/pracas-pedagio` (HU10, ampliado)
- **Request**: `nome`, `valor`, `vigenteDesde` e, opcionalmente, `latitude` e `longitude` (**juntas**). **400**: só uma das duas, ou fora de -90..90 / -180..180.
- **Response 201** e `GET /api/v1/pracas-pedagio`: acrescentam `latitude` e `longitude` (nulos enquanto a praça não tem localização).

## `PUT /api/v1/pracas-pedagio/{id}/localizacao`
- Administrador do tenant. **Request**: `{ latitude, longitude }`; as duas nulas removem a localização. **200**: a praça. **400**: coordenadas incompletas ou fora dos limites. **404**: praça inexistente ou de outro tenant.

## `POST /api/v1/entregas/{entregaId}/rotas/calcular` (HU03, ampliado)
Cada item de `alternativas` acrescenta `pracasPedagio: [{ pracaId, nome, valor }]` (`valor` = vigente por passagem hoje, só para exibir) e `possuiPedagio` passa a ser verdadeiro também quando o traçado passa por praça cadastrada mesmo que o motor de rotas não marque pedágio. O mesmo vale para `rotaEscolhida` em `.../rotas/selecionar` (rota própria inclusive).

## `TrechoPedagio` (em `pracasPedagio`/`pracasPedagioFinal` do trajeto, HU04)
`{ descricao, valorCadastrado, pracaId?, valorUnitario? }` — com `pracaId`, `valorUnitario` é o valor por passagem **congelado** quando o cálculo foi registrado; `valorCadastrado = false` sem `valorUnitario` é uma praça sem valor vigente na data; sem `pracaId` é o indicador genérico do motor de rotas (nenhuma praça cadastrada no traçado).
