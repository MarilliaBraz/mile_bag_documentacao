# Feature Specification: HU28 — Ver quando o BDO está com endereço ou telefone incompleto

**Feature Branch**: `feature/oportunidades-campo-hu28-hu30`

**Created**: 2026-10-22

**Status**: Implementada (documentação enxuta — sem plan/research/quickstart)

**Origem**: `evidencias/analise-oportunidades.md` §2.2 (pesquisa com entregadores, Q8: endereço incompleto 100%, telefone errado 66,7%). HU em `../../HUs/motorista/HU28-sinalizar-dados-incompletos-bdo.md`. Requisitos: RN15, RI16.

**Ajuste em relação à proposta da análise**: a análise sugeria validar na tela de conferência do OCR (RI01), mas desde 2026-09-09 a via principal do BDO é o e-mail (RF21), que **não passa pela conferência**. Por isso a regra é avaliada sobre o próprio BDO e exposta nas três telas.

## User Scenarios & Testing

### User Story 1 - O motorista vê o que falta antes de sair (Priority: P1)

**Acceptance Scenarios**:

1. **Given** um BDO com endereço sem número e sem telefone, **When** o motorista abre a lista de disponíveis, **Then** o cartão mostra "Endereço sem número (use S/N se não houver)" e "Telefone do passageiro não informado", e o botão "Assumir entrega" continua habilitado.
2. **Given** a mesma entrega já assumida, **When** o motorista abre o detalhe, **Then** o mesmo aviso aparece abaixo do endereço.
3. **Given** a conferência do BDO fotografado (HU01), **When** o motorista corrige o endereço para incluir o número, **Then** o aviso de endereço some na hora (a regra roda também no app); confirmar nunca é bloqueado.
4. **Given** um endereço "Rodovia GO-020, S/N, Km 5", **Then** não há aviso de endereço ("S/N" conta como número informado).
5. **Given** um telefone com 10 a 13 dígitos (com ou sem DDI 55, com qualquer pontuação), **Then** não há aviso; com menos de 10 ou mais de 13 dígitos, "Telefone com número de dígitos inválido (informe o DDD)".

## Requirements

- **FR-001**: `CompletudeContatoBdo.avaliar(endereco, telefone)` (business/bdo/model) devolve as pendências `ENDERECO_AUSENTE`, `ENDERECO_SEM_NUMERO`, `TELEFONE_AUSENTE`, `TELEFONE_INVALIDO`; `Bdo.pendenciasDeContato()` a aplica.
- **FR-002**: `pendenciasContato` (lista, vazia quando completo) acrescentada a `BdoResponse` (HU01), `ItemBdoDisponivelResponse` e `ItemPainelDetalheResponse` (HU19) — contrato em `contracts/pendencias-contato-api.md`.
- **FR-003**: o app repete a regra em `captura-bdo/completudeContato.ts` só para a conferência acompanhar a digitação; as duas implementações mudam juntas.
- **FR-004**: nada é bloqueado (RN15) e nada é persistido — a pendência é calculada na leitura, sem migração.

## Notas / limites conhecidos

- "Telefone errado" (o dado da pesquisa) só é detectável quando o formato está errado; um número válido mas de outra pessoa não tem como ser identificado.
- O e-mail do passageiro ausente não entra no aviso: a pesquisa apontou endereço e telefone. Sem e-mail a entrega fica sem mensageria (RD02), o que a HU18 já mostra na conversa.
