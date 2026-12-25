# API — QuemPoupaMais

## Supabase RPCs

As operações financeiras devem ser chamadas pelo cliente Supabase autenticado. O cliente nunca insere, atualiza ou remove linhas diretamente em `public.transactions`.

### `record_deposit`

Registra um depósito no ledger do participante.

```ts
const { data: transactionId, error } = await supabase.rpc('record_deposit', {
  p_challenge_id: challengeId,
  p_amount_cents: amountInCents,
  p_idempotency_key: requestId,
  p_occurred_at: occurredAtIso, // instante ISO persistido junto à chave de idempotência
  p_description: description, // opcional
});
```

### `record_withdrawal`

Registra uma retirada se o saldo disponível for suficiente no momento da confirmação.

```ts
const { data: transactionId, error } = await supabase.rpc('record_withdrawal', {
  p_challenge_id: challengeId,
  p_amount_cents: amountInCents,
  p_idempotency_key: requestId,
  p_occurred_at: occurredAtIso, // instante ISO persistido junto à chave de idempotência
  p_description: description, // opcional
});
```

### Contrato e garantias

- `p_amount_cents` é inteiro positivo em centavos; não enviar valores de ponto flutuante.
- A identidade é obtida do JWT por `auth.uid()`; não existe parâmetro de usuário.
- O participante deve estar inscrito no desafio, que precisa estar no estado `active`.
- `p_occurred_at` deve estar no intervalo do desafio e entre agora e 24 horas atrás.
- `p_occurred_at` é obrigatório. O cliente deve gerar e persistir o instante ISO junto com a chave antes do primeiro envio. A chave de idempotência é UUID; repetir uma solicitação exige repetir a mesma chave e o payload completo.
- A resposta de sucesso é o UUID da transação. Erros SQL devem ser tratados sem assumir que a operação foi confirmada.
- Retiradas são serializadas por participante/desafio e não podem consumir saldo já gasto por outra retirada concorrente.

### Códigos de erro esperados

| SQLSTATE | Significado |
|---|---|
| `42501` | Usuário não autenticado ou não participante |
| `22023` | Argumentos inválidos, instante fora da janela ou chave reutilizada com payload diferente |
| `P0001` | Desafio inexistente/inativo ou saldo insuficiente |

A camada cliente deve apresentar mensagens compreensíveis sem expor detalhes internos do banco.

## Ainda não disponibilizado

- Simulação de retirada e cálculo de penalidade.
- Cálculo de score, consistência, conquistas, XP e ranking.
- Correção/estorno administrativo.
- Projeção de saldo para compartilhamento no grupo.
