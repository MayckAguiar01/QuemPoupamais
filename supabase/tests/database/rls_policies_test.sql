begin;
select plan(13);

insert into auth.users (id, email)
values
  ('10000000-0000-4000-8000-000000000001', 'owner@quemoupamais.test'),
  ('10000000-0000-4000-8000-000000000002', 'member@quemoupamais.test'),
  ('10000000-0000-4000-8000-000000000003', 'outsider@quemoupamais.test');

insert into public.groups (id, name, created_by)
values ('20000000-0000-4000-8000-000000000001', 'Grupo de teste',
        '10000000-0000-4000-8000-000000000001');

insert into public.group_members (group_id, user_id, role)
values ('20000000-0000-4000-8000-000000000001',
        '10000000-0000-4000-8000-000000000002', 'member');

insert into public.challenges (
  id, group_id, created_by, name, goal_amount_cents, starts_at, ends_at, status
)
values (
  '30000000-0000-4000-8000-000000000001',
  '20000000-0000-4000-8000-000000000001',
  '10000000-0000-4000-8000-000000000001',
  'Desafio de teste', 100000, now() - interval '1 day', now() + interval '10 days', 'active'
);

insert into public.challenge_members (challenge_id, user_id)
values
  ('30000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001'),
  ('30000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000002');

insert into public.transactions (challenge_id, user_id, type, amount_cents, occurred_at, idempotency_key)
values
  ('30000000-0000-4000-8000-000000000001',
   '10000000-0000-4000-8000-000000000001', 'deposit', 2500, now() - interval '2 hours',
   '40000000-0000-4000-8000-000000000001'),
  ('30000000-0000-4000-8000-000000000001',
   '10000000-0000-4000-8000-000000000002', 'deposit', 5000, now() - interval '1 hour',
   '40000000-0000-4000-8000-000000000002');

insert into public.feed_posts (id, group_id, author_id, body)
values ('50000000-0000-4000-8000-000000000001',
        '20000000-0000-4000-8000-000000000001',
        '10000000-0000-4000-8000-000000000001', 'Primeiro post do grupo');

select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000001', true);
set local role authenticated;

select is((select count(*) from public.groups)::bigint, 1::bigint,
  'group owner can read their group');
select is((select count(*) from public.group_members)::bigint, 2::bigint,
  'group member can read the active membership list');
select is((select count(*) from public.transactions)::bigint, 1::bigint,
  'participant can read their own financial ledger entries');
select is((
  select count(*) from public.transactions
  where user_id = '10000000-0000-4000-8000-000000000002'
)::bigint, 0::bigint, 'participant cannot read another member raw financial entries');
select is((
  select count(*) from public.profiles
  where id = '10000000-0000-4000-8000-000000000002'
)::bigint, 1::bigint, 'authenticated users can read only the safe public profile projection');

with changed as (
  update public.profiles
  set display_name = 'Nome alterado indevidamente'
  where id = '10000000-0000-4000-8000-000000000002'
  returning id
)
select is((select count(*) from changed)::bigint, 0::bigint,
  'participant cannot update another user profile');

select throws_ok(
  $sql$
    insert into public.transactions (
      challenge_id, user_id, type, amount_cents, occurred_at, idempotency_key
    )
    values (
      '30000000-0000-4000-8000-000000000001',
      '10000000-0000-4000-8000-000000000001',
      'withdrawal', 100, now(),
      '40000000-0000-4000-8000-000000000003'
    )
  $sql$,
  '42501', null, 'authenticated clients cannot insert directly into the financial ledger'
);

select throws_ok(
  $$update public.profiles set xp_total = 999999 where id = '10000000-0000-4000-8000-000000000001'$$,
  '42501', null, 'authenticated clients cannot modify XP projections'
);

reset role;
select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000002', true);
set local role authenticated;

select is((select count(*) from public.groups)::bigint, 1::bigint,
  'another active group member can read the shared group');
select is((select count(*) from public.transactions)::bigint, 1::bigint,
  'another participant sees only their own ledger entries');

reset role;
select set_config('request.jwt.claim.sub', '10000000-0000-4000-8000-000000000003', true);
set local role authenticated;

select is((select count(*) from public.groups)::bigint, 0::bigint,
  'non-member cannot discover private groups');
select is((select count(*) from public.challenges)::bigint, 0::bigint,
  'non-member cannot discover private challenges');
select is((select count(*) from public.feed_posts)::bigint, 0::bigint,
  'non-member cannot read a private group feed');

reset role;
select * from finish();
rollback;
