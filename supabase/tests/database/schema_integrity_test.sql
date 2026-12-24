begin;
select plan(19);

select has_table('public', 'profiles', 'profiles table exists');
select has_table('public', 'groups', 'groups table exists');
select has_table('public', 'group_members', 'group_members table exists');
select has_table('public', 'challenges', 'challenges table exists');
select has_table('public', 'challenge_rules', 'challenge_rules table exists');
select has_table('public', 'challenge_members', 'challenge_members table exists');
select has_table('public', 'transactions', 'transactions ledger exists');
select has_table('public', 'challenge_scores', 'challenge_scores projection exists');
select has_table('public', 'score_events', 'score_events ledger exists');
select has_table('public', 'achievements', 'achievements catalog exists');
select has_table('public', 'user_achievements', 'user_achievements table exists');
select has_table('public', 'xp_events', 'xp_events ledger exists');
select has_table('public', 'user_privacy_settings', 'privacy settings table exists');
select has_table('public', 'feed_posts', 'feed_posts table exists');
select has_table('public', 'comments', 'comments table exists');
select has_table('public', 'reactions', 'reactions table exists');

select ok(
  not exists (
    select 1 from pg_catalog.pg_class as c
    join pg_catalog.pg_namespace as n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity
  ),
  'row level security is enabled on every public application table'
);

select has_column(
  'public', 'transactions', 'amount_cents',
  'financial ledger stores the amount in cents'
);
select has_column(
  'public', 'transactions', 'idempotency_key',
  'financial ledger stores an idempotency key'
);

select * from finish();
rollback;
