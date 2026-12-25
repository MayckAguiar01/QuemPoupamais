begin;
select plan(33);

-- Three users, two unrelated private groups and one challenge per group.
insert into auth.users (id, email) values
  ('61000000-0000-4000-8000-000000000001', 'alice@isolation.test'),
  ('61000000-0000-4000-8000-000000000002', 'bob@isolation.test'),
  ('61000000-0000-4000-8000-000000000003', 'carol@isolation.test');

insert into public.groups (id, name, created_by) values
  ('62000000-0000-4000-8000-000000000001', 'Grupo A', '61000000-0000-4000-8000-000000000001'),
  ('62000000-0000-4000-8000-000000000002', 'Grupo B', '61000000-0000-4000-8000-000000000003');

insert into public.group_members (group_id, user_id, role) values
  ('62000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000002', 'member');

insert into public.challenges (
  id, group_id, created_by, name, goal_amount_cents, starts_at, ends_at, status
) values
  ('63000000-0000-4000-8000-000000000001', '62000000-0000-4000-8000-000000000001',
   '61000000-0000-4000-8000-000000000001', 'Desafio A', 10000, now() - interval '1 day',
   now() + interval '10 days', 'active'),
  ('63000000-0000-4000-8000-000000000002', '62000000-0000-4000-8000-000000000002',
   '61000000-0000-4000-8000-000000000003', 'Desafio B', 10000, now() - interval '1 day',
   now() + interval '10 days', 'active');

insert into public.challenge_members (challenge_id, user_id) values
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000001'),
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000002'),
  ('63000000-0000-4000-8000-000000000002', '61000000-0000-4000-8000-000000000003');

insert into public.transactions (
  challenge_id, user_id, type, amount_cents, occurred_at, idempotency_key
) values
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000001',
   'deposit', 1000, now(), '64000000-0000-4000-8000-000000000001'),
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000002',
   'deposit', 2000, now(), '64000000-0000-4000-8000-000000000002'),
  ('63000000-0000-4000-8000-000000000002', '61000000-0000-4000-8000-000000000003',
   'deposit', 3000, now(), '64000000-0000-4000-8000-000000000003');

insert into public.challenge_scores (challenge_id, user_id, economy_points, net_amount_cents) values
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000001', 70, 1000),
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000002', 140, 2000),
  ('63000000-0000-4000-8000-000000000002', '61000000-0000-4000-8000-000000000003', 210, 3000);

insert into public.score_events (
  challenge_id, user_id, category, points_delta, reason_code, idempotency_key
) values
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000001',
   'economy', 70, 'test', 'score-a'),
  ('63000000-0000-4000-8000-000000000002', '61000000-0000-4000-8000-000000000003',
   'economy', 70, 'test', 'score-b');

insert into public.achievements (id, code, name, description, category) values
  ('65000000-0000-4000-8000-000000000001', 'test-badge', 'Semente', 'Conquista de teste', 'test');

insert into public.user_achievements (challenge_id, user_id, achievement_id) values
  ('63000000-0000-4000-8000-000000000001', '61000000-0000-4000-8000-000000000001',
   '65000000-0000-4000-8000-000000000001');

insert into public.xp_events (user_id, event_type, xp_amount, source_type, idempotency_key) values
  ('61000000-0000-4000-8000-000000000001', 'test', 10, 'test', 'xp-a'),
  ('61000000-0000-4000-8000-000000000003', 'test', 20, 'test', 'xp-b');

insert into public.feed_posts (id, group_id, author_id, body) values
  ('66000000-0000-4000-8000-000000000001', '62000000-0000-4000-8000-000000000001',
   '61000000-0000-4000-8000-000000000001', 'Post do grupo A'),
  ('66000000-0000-4000-8000-000000000002', '62000000-0000-4000-8000-000000000002',
   '61000000-0000-4000-8000-000000000003', 'Post do grupo B');

insert into public.comments (id, post_id, author_id, body) values
  ('67000000-0000-4000-8000-000000000001', '66000000-0000-4000-8000-000000000001',
   '61000000-0000-4000-8000-000000000001', 'Comentário A'),
  ('67000000-0000-4000-8000-000000000002', '66000000-0000-4000-8000-000000000002',
   '61000000-0000-4000-8000-000000000003', 'Comentário B');

insert into public.reactions (id, post_id, user_id, reaction) values
  ('68000000-0000-4000-8000-000000000001', '66000000-0000-4000-8000-000000000001',
   '61000000-0000-4000-8000-000000000001', '👏'),
  ('68000000-0000-4000-8000-000000000002', '66000000-0000-4000-8000-000000000002',
   '61000000-0000-4000-8000-000000000003', '👏');

select set_config('request.jwt.claim.sub', '61000000-0000-4000-8000-000000000001', true);
set local role authenticated;

select is((select count(*) from public.groups)::bigint, 1::bigint, 'user sees only their private group');
select is((select count(*) from public.groups where id = '62000000-0000-4000-8000-000000000002')::bigint,
  0::bigint, 'user cannot discover an unrelated group');
select is((select count(*) from public.group_members)::bigint, 2::bigint, 'user sees active memberships in own group');
select is((select count(*) from public.group_members where group_id = '62000000-0000-4000-8000-000000000002')::bigint,
  0::bigint, 'user cannot enumerate memberships of unrelated group');
select is((select count(*) from public.challenges)::bigint, 1::bigint, 'user sees challenges in own group only');
select is((select count(*) from public.challenges where id = '63000000-0000-4000-8000-000000000002')::bigint,
  0::bigint, 'user cannot discover unrelated challenge');
select is((select count(*) from public.challenge_members)::bigint, 2::bigint, 'user sees participants in own challenge');
select is((select count(*) from public.challenge_members where challenge_id = '63000000-0000-4000-8000-000000000002')::bigint,
  0::bigint, 'user cannot enumerate participants of unrelated challenge');
select is((select count(*) from public.transactions)::bigint, 1::bigint, 'user sees only own ledger entries');
select is((select count(*) from public.transactions where user_id <> auth.uid())::bigint,
  0::bigint, 'user cannot read another participant ledger');
select is((select count(*) from public.challenge_scores)::bigint, 1::bigint, 'user sees only own score projection');
select is((select count(*) from public.score_events)::bigint, 1::bigint, 'user sees only own score events');
select is((select count(*) from public.user_achievements)::bigint, 1::bigint,
  'user sees achievements earned inside own group challenge');
select is((select count(*) from public.xp_events)::bigint, 1::bigint, 'user sees only own XP history');
select is((select count(*) from public.user_privacy_settings)::bigint, 1::bigint,
  'user sees only their privacy settings');
select is((select count(*) from public.feed_posts)::bigint, 1::bigint, 'user sees feed posts in own group');
select is((select count(*) from public.comments)::bigint, 1::bigint, 'user sees comments in own group feed');
select is((select count(*) from public.reactions)::bigint, 1::bigint, 'user sees reactions in own group feed');

select throws_ok(
  $sql$insert into public.feed_posts (group_id, author_id, body)
       values ('62000000-0000-4000-8000-000000000002', auth.uid(), 'Tentativa cross-group')$sql$,
  '42501', null, 'user cannot publish into an unrelated group'
);
select throws_ok(
  $sql$insert into public.comments (post_id, author_id, body)
       values ('66000000-0000-4000-8000-000000000002', auth.uid(), 'Tentativa cross-group')$sql$,
  '42501', null, 'user cannot comment on an unrelated group post'
);
select throws_ok(
  $sql$insert into public.reactions (post_id, user_id, reaction)
       values ('66000000-0000-4000-8000-000000000002', auth.uid(), '👏')$sql$,
  '42501', null, 'user cannot react to an unrelated group post'
);
select throws_ok(
  $sql$insert into public.challenge_members (challenge_id, user_id)
       values ('63000000-0000-4000-8000-000000000002', auth.uid())$sql$,
  '42501', null, 'user cannot join a challenge outside their group'
);
select throws_ok(
  $sql$insert into public.group_members (group_id, user_id, role)
       values ('62000000-0000-4000-8000-000000000002', auth.uid(), 'admin')$sql$,
  '42501', null, 'client cannot self-assign group membership or role'
);

with changed as (
  update public.feed_posts set body = 'alterado' where id = '66000000-0000-4000-8000-000000000002' returning id
)
select is((select count(*) from changed)::bigint, 0::bigint, 'user cannot edit another group post');
with removed as (
  delete from public.comments where id = '67000000-0000-4000-8000-000000000002' returning id
)
select is((select count(*) from removed)::bigint, 0::bigint, 'user cannot delete another group comment');
with removed as (
  delete from public.reactions where id = '68000000-0000-4000-8000-000000000002' returning id
)
select is((select count(*) from removed)::bigint, 0::bigint, 'user cannot delete another group reaction');
with changed as (
  update public.groups set name = 'Invadido'
  where id = '62000000-0000-4000-8000-000000000002' returning id
)
select is((select count(*) from changed)::bigint, 0::bigint,
  'user cannot modify an unrelated private group');
with changed as (
  update public.user_privacy_settings set show_financial_values = true
  where user_id = '61000000-0000-4000-8000-000000000003' returning user_id
)
select is((select count(*) from changed)::bigint, 0::bigint,
  'user cannot change another user privacy consent');
select throws_ok(
  $$update public.challenge_scores set economy_points = 700
    where user_id = '61000000-0000-4000-8000-000000000003'$$,
  '42501', null, 'client cannot modify another users score projection'
);

select throws_ok(
  $sql$insert into public.challenges (
         group_id, created_by, name, goal_amount_cents, starts_at, ends_at
       ) values (
         '62000000-0000-4000-8000-000000000002', auth.uid(), 'Desafio invasor',
         5000, now(), now() + interval '1 day'
       )$sql$,
  '42501', null, 'ordinary member cannot create a challenge in another private group'
);

reset role;
set local role anon;
select throws_ok(
  $sql$select * from public.groups$sql$,
  '42501', null, 'anonymous role cannot read private groups'
);
select throws_ok(
  $sql$select * from public.transactions$sql$,
  '42501', null, 'anonymous role cannot read financial ledger'
);
select throws_ok(
  $sql$select * from public.feed_posts$sql$,
  '42501', null, 'anonymous role cannot read private group feed'
);
reset role;
select * from finish();
rollback;
