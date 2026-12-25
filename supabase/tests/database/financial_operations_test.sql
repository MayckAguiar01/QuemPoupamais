begin;
select plan(14);

insert into auth.users (id, email)
values
  ('61000000-0000-4000-8000-000000000001', 'financial-owner@quemoupamais.test'),
  ('61000000-0000-4000-8000-000000000002', 'financial-outsider@quemoupamais.test');

insert into public.groups (id, name, created_by)
values (
  '62000000-0000-4000-8000-000000000001',
  'Grupo financeiro',
  '61000000-0000-4000-8000-000000000001'
);

insert into public.challenges (
  id, group_id, created_by, name, goal_amount_cents, starts_at, ends_at, status
)
values
  (
    '63000000-0000-4000-8000-000000000001',
    '62000000-0000-4000-8000-000000000001',
    '61000000-0000-4000-8000-000000000001',
    'Desafio ativo', 100000, now() - interval '2 days', now() + interval '10 days', 'active'
  ),
  (
    '63000000-0000-4000-8000-000000000002',
    '62000000-0000-4000-8000-000000000001',
    '61000000-0000-4000-8000-000000000001',
    'Desafio em rascunho', 100000, now() - interval '2 days', now() + interval '10 days', 'draft'
  ),
  (
    '63000000-0000-4000-8000-000000000003',
    '62000000-0000-4000-8000-000000000001',
    '61000000-0000-4000-8000-000000000001',
    'Desafio fora do período', 100000, now() - interval '30 minutes', now() + interval '10 days', 'active'
  );

insert into public.challenge_members (challenge_id, user_id)
values
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000001'),
  ('63000000-0000-4000-8000-000000000002', '61000000-0000-4000-8000-000000000001'),
  ('63000000-0000-4000-8000-000000000003', '61000000-0000-4000-8000-000000000001');

select set_config('request.jwt.claim.sub', '61000000-0000-4000-8000-000000000001', true);
set local role authenticated;

select lives_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000001',
    5000,
    '64000000-0000-4000-8000-000000000001',
    pg_catalog.clock_timestamp() - interval '1 hour',
    'Depósito inicial'
  )$$,
  'authenticated participant can record a deposit'
);

select is(
  (select count(*) from public.transactions
   where idempotency_key = '64000000-0000-4000-8000-000000000001')::bigint,
  1::bigint,
  'deposit is persisted exactly once'
);

select lives_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000001',
    5000,
    '64000000-0000-4000-8000-000000000001',
    pg_catalog.clock_timestamp() - interval '1 hour',
    'Depósito inicial'
  )$$,
  'repeating the same deposit request is idempotent'
);

select is(
  (select count(*) from public.transactions
   where idempotency_key = '64000000-0000-4000-8000-000000000001')::bigint,
  1::bigint,
  'idempotent retry does not create another ledger row'
);

select throws_ok(
  $$select public.record_withdrawal(
    '63000000-0000-4000-8000-000000000001',
    5001,
    '64000000-0000-4000-8000-000000000002',
    pg_catalog.clock_timestamp()
  )$$,
  'P0001',
  'Withdrawal exceeds available balance',
  'withdrawal greater than available balance is rejected'
);

select lives_ok(
  $$select public.record_withdrawal(
    '63000000-0000-4000-8000-000000000001',
    2000,
    '64000000-0000-4000-8000-000000000003',
    pg_catalog.clock_timestamp()
  )$$,
  'withdrawal within available balance is accepted'
);

select is(
  (select pg_catalog.sum(
     case when type = 'deposit' then amount_cents else -amount_cents end
   )
   from public.transactions
   where challenge_id = '63000000-0000-4000-8000-000000000001'
     and user_id = '61000000-0000-4000-8000-000000000001'
     and status = 'posted')::numeric,
  3000::numeric,
  'ledger net balance reflects the accepted withdrawal'
);

select throws_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000001',
    100,
    '64000000-0000-4000-8000-000000000004',
    pg_catalog.clock_timestamp() - interval '25 hours'
  )$$,
  '22023',
  'Occurrence time must be within the previous 24 hours',
  'occurrence older than 24 hours is rejected'
);

select throws_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000001',
    100,
    '64000000-0000-4000-8000-000000000005',
    pg_catalog.clock_timestamp() + interval '1 minute'
  )$$,
  '22023',
  'Occurrence time must be within the previous 24 hours',
  'future occurrence time is rejected'
);

select throws_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000003',
    100,
    '64000000-0000-4000-8000-000000000006',
    pg_catalog.clock_timestamp() - interval '1 hour'
  )$$,
  '22023',
  'Occurrence time is outside the challenge period',
  'occurrence outside challenge period is rejected'
);

select throws_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000002',
    100,
    '64000000-0000-4000-8000-000000000007',
    pg_catalog.clock_timestamp()
  )$$,
  'P0001',
  'Challenge is not active or does not exist',
  'transactions cannot be recorded in a draft challenge'
);

select throws_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000001',
    100,
    '64000000-0000-4000-8000-000000000008',
    pg_catalog.clock_timestamp()
  )$$,
  '22023',
  'Idempotency key already used with a different request',
  'reusing an idempotency key with a different payload is rejected'
);

reset role;
select set_config('request.jwt.claim.sub', '61000000-0000-4000-8000-000000000002', true);
set local role authenticated;

select throws_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000001',
    100,
    '64000000-0000-4000-8000-000000000009',
    pg_catalog.clock_timestamp()
  )$$,
  '42501',
  'User is not a participant in this challenge',
  'non-participants cannot record transactions'
);

select throws_ok(
  $$select public.record_deposit(
    '63000000-0000-4000-8000-000000000001',
    0,
    '64000000-0000-4000-8000-000000000010',
    pg_catalog.clock_timestamp()
  )$$,
  '22023',
  'Invalid financial transaction arguments',
  'zero-value transactions are rejected'
);

reset role;
select * from finish();
rollback;
