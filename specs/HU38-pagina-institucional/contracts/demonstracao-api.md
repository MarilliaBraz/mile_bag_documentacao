# Contrato: pedido de demonstração (HU38)

## `POST /api/v1/publico/demonstracao` (público, sem token)

```json
{
  "nome": "Ana Lima",
  "empresa": "Transportes Exemplo",
  "perfil": "EMPRESA_ENTREGA",
  "email": "ana@exemplo.com",
  "telefone": "+55 62 99999-0000",
  "mensagem": "Atendemos GYN e BSB.",
  "consentimento": true,
  "site": "",
  "preenchidoEmMs": 42000
}
```

| Campo | Regra |
|---|---|
| `nome` | obrigatório, 2 a 100 caracteres |
| `empresa` | obrigatório, 2 a 120 caracteres |
| `perfil` | `EMPRESA_ENTREGA` ou `COMPANHIA_AEREA` |
| `email` | obrigatório, e-mail válido, até 254 |
| `telefone` | opcional, até 30, só dígitos, espaço e `+ ( ) -` |
| `mensagem` | opcional, até 2000 |
| `consentimento` | precisa ser `true` |
| `site` | campo-isca: vem vazio do formulário |
| `preenchidoEmMs` | milissegundos entre abrir a página e enviar |

Respostas:

- `204`: pedido enviado por e-mail. Também `204`, **sem envio**, quando `site` vem preenchido ou `preenchidoEmMs < 3000` (o robô não fica sabendo).
- `400` `regra-de-negocio` / `campo-invalido`: validação.
- `429` `limite-demonstracao`: mais de 5 pedidos do mesmo IP na última hora.
- `503` `envio-indisponivel`: SMTP desligado ou falha no envio.

O IP é o primeiro valor de `X-Forwarded-For` (o Caddy o preenche) ou o endereço da conexão.

## E-mail

- Para: `milebag.demonstracao.destino`. Responder para: o `email` do pedido.
- Assunto: `Pedido de demonstração - <empresa> (<Empresa de entrega | Companhia aérea>)`.
- Corpo: nome, empresa, perfil, e-mail, telefone ("não informado"), mensagem e data/hora em `milebag.fuso-horario`.
