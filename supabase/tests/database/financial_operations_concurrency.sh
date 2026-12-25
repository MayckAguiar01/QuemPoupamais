#!/usr/bin/env bash
set -euo pipefail

# Exercises two independent PostgreSQL sessions against the same participant row.
DB_CONTAINER="supabase_db_quemoupamais"
USER_ID="65000000-0000-4000-8000-000000000001"
GROUP_ID="66000000-0000-4000-8000-000000000001"
CHALLENGE_ID="67000000-0000-4000-8000-000000000001"
DEPOSIT_KEY="68000000-0000-4000-8000-000000000001"
WITHDRAWAL_KEY_A="68000000-0000-4000-8000-000000000002"
WITHDRAWAL_KEY_B="68000000-0000-4000-8000-000000000003"

psql_db() {
  docker exec -i "$DB_CONTAINER" psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres "$@"
}

psql_db <<SQL
insert into auth.users (id, email)
values ('$USER_ID', 'financial-concurrency@quemoupamais.test');

insert into public.groups (id, name, created_by)
values ('$GROUP_ID', 'Grupo concorrência', '$USER_ID');

insert into public.challenges (
  id, group_id, created_by, name, goal_amount_cents, starts_at, ends_at, status
)
values (
  '$CHALLENGE_ID', '$GROUP_ID', '$USER_ID', 'Desafio concorrente',
  100000, now() - interval '1 day', now() + interval '1 day', 'active'
);

insert into public.challenge_members (challenge_id, user_id)
values ('$CHALLENGE_ID', '$USER_ID');

set request.jwt.claim.sub = '$USER_ID';
set role authenticated;
select public.record_deposit(
  '$CHALLENGE_ID', 10000, '$DEPOSIT_KEY', pg_catalog.clock_timestamp(), 'Saldo para teste concorrente'
);
reset role;
SQL

run_withdrawal() {
  local key="$1"
  local output="$2"
  docker exec "$DB_CONTAINER" psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres \
    -c "set request.jwt.claim.sub = '$USER_ID'; set role authenticated; select public.record_withdrawal('$CHALLENGE_ID', 7000, '$key', pg_catalog.clock_timestamp(), 'Retirada concorrente');" \
    >"$output" 2>&1
}

output_a="$(mktemp)"
output_b="$(mktemp)"
trap 'rm -f "$output_a" "$output_b"' EXIT

run_withdrawal "$WITHDRAWAL_KEY_A" "$output_a" &
pid_a=$!
run_withdrawal "$WITHDRAWAL_KEY_B" "$output_b" &
pid_b=$!

set +e
wait "$pid_a"
status_a=$?
wait "$pid_b"
status_b=$?
set -e

if ! { { [ "$status_a" -eq 0 ] && [ "$status_b" -ne 0 ]; } || { [ "$status_a" -ne 0 ] && [ "$status_b" -eq 0 ]; }; }; then
  echo "Expected exactly one concurrent withdrawal to succeed."
  cat "$output_a" "$output_b"
  exit 1
fi

if [ "$status_a" -ne 0 ]; then
  grep -q "Withdrawal exceeds available balance" "$output_a"
else
  grep -q "Withdrawal exceeds available balance" "$output_b"
fi

balance="$(psql_db -Atc "select coalesce(sum(case when type = 'deposit' then amount_cents else -amount_cents end), 0) from public.transactions where challenge_id = '$CHALLENGE_ID' and user_id = '$USER_ID' and status = 'posted';")"

if [ "$balance" != "3000" ]; then
  echo "Expected final balance 3000 cents, received: $balance"
  cat "$output_a" "$output_b"
  exit 1
fi

echo "PASS: exactly one of two concurrent 7000-cent withdrawals succeeded."
echo "PASS: the rejected withdrawal failed for insufficient balance."
echo "PASS: final ledger balance is $balance cents (never negative)."
