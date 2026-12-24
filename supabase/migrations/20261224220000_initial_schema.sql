-- Initial relational model and row-level security for QuemPoupaMais.
-- Financial writes and score mutations are intentionally server-only in this phase.

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to authenticated;

create type public.group_member_role as enum ('owner', 'admin', 'member');
create type public.challenge_status as enum ('draft', 'active', 'completed');
create type public.transaction_type as enum ('deposit', 'withdrawal');
create type public.transaction_status as enum ('posted', 'voided');
create type public.score_event_category as enum ('economy', 'consistency', 'achievement', 'penalty');
create type public.feed_post_kind as enum ('text', 'milestone', 'achievement', 'ranking_change');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Novo poupador' check (char_length(btrim(display_name)) between 1 and 80),
  avatar_url text check (avatar_url is null or char_length(avatar_url) <= 2048),
  xp_total bigint not null default 0 check (xp_total >= 0),
  level_number integer not null default 1 check (level_number >= 1),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.groups (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(btrim(name)) between 2 and 80),
  description text check (description is null or char_length(description) <= 500),
  created_by uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.group_members (
  group_id uuid not null references public.groups(id) on delete restrict,
  user_id uuid not null references public.profiles(id) on delete restrict,
  role public.group_member_role not null default 'member',
  joined_at timestamptz not null default now(),
  left_at timestamptz,
  primary key (group_id, user_id),
  constraint group_members_left_after_join check (left_at is null or left_at >= joined_at)
);

create table public.challenges (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete restrict,
  created_by uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  name text not null check (char_length(btrim(name)) between 2 and 80),
  description text check (description is null or char_length(description) <= 1000),
  goal_amount_cents bigint not null check (goal_amount_cents > 0),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  -- Nullable until the product owner confirms the authoritative civil-timezone rule.
  timezone_name text,
  status public.challenge_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint challenges_date_range check (ends_at > starts_at),
  constraint challenges_id_group_unique unique (id, group_id)
);

create table public.challenge_rules (
  challenge_id uuid primary key references public.challenges(id) on delete restrict,
  rules_version text not null check (char_length(btrim(rules_version)) between 1 and 40),
  rules jsonb not null check (jsonb_typeof(rules) = 'object'),
  created_by uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  created_at timestamptz not null default now(),
  frozen_at timestamptz
);

create table public.challenge_members (
  challenge_id uuid not null references public.challenges(id) on delete restrict,
  user_id uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  joined_at timestamptz not null default now(),
  primary key (challenge_id, user_id)
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null,
  user_id uuid not null,
  type public.transaction_type not null,
  amount_cents bigint not null check (amount_cents > 0),
  occurred_at timestamptz not null,
  created_at timestamptz not null default now(),
  description text check (description is null or char_length(description) <= 500),
  status public.transaction_status not null default 'posted',
  idempotency_key uuid not null unique,
  voided_at timestamptz,
  voided_by uuid references public.profiles(id) on delete restrict,
  void_reason text,
  constraint transactions_participant_fk
    foreign key (challenge_id, user_id)
    references public.challenge_members(challenge_id, user_id) on delete restrict,
  constraint transactions_void_metadata_check check (
    (status = 'posted' and voided_at is null and voided_by is null and void_reason is null)
    or (status = 'voided' and voided_at is not null and voided_by is not null
        and nullif(btrim(void_reason), '') is not null)
  )
);

create table public.challenge_scores (
  challenge_id uuid not null,
  user_id uuid not null,
  economy_points smallint not null default 0 check (economy_points between 0 and 700),
  consistency_points smallint not null default 0 check (consistency_points between 0 and 200),
  achievement_points smallint not null default 0 check (achievement_points between 0 and 100),
  penalty_points smallint not null default 0 check (penalty_points between 0 and 20),
  final_points smallint generated always as (
    greatest(0, economy_points::integer + consistency_points::integer
      + achievement_points::integer - penalty_points::integer)::smallint
  ) stored,
  net_amount_cents bigint not null default 0 check (net_amount_cents >= 0),
  achievements_count integer not null default 0 check (achievements_count >= 0),
  calculated_at timestamptz not null default now(),
  primary key (challenge_id, user_id),
  constraint challenge_scores_participant_fk
    foreign key (challenge_id, user_id)
    references public.challenge_members(challenge_id, user_id) on delete restrict
);

create table public.score_events (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null,
  user_id uuid not null,
  category public.score_event_category not null,
  points_delta integer not null check (points_delta <> 0),
  reason_code text not null check (char_length(btrim(reason_code)) between 1 and 80),
  source_transaction_id uuid references public.transactions(id) on delete restrict,
  idempotency_key text not null unique check (char_length(btrim(idempotency_key)) between 1 and 128),
  created_at timestamptz not null default now(),
  constraint score_events_points_direction check (
    (category = 'penalty' and points_delta < 0)
    or (category <> 'penalty' and points_delta > 0)
  ),
  constraint score_events_participant_fk
    foreign key (challenge_id, user_id)
    references public.challenge_members(challenge_id, user_id) on delete restrict
);

create table public.achievements (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (char_length(btrim(code)) between 1 and 80),
  name text not null check (char_length(btrim(name)) between 1 and 100),
  description text not null check (char_length(btrim(description)) between 1 and 500),
  category text not null check (char_length(btrim(category)) between 1 and 40),
  criteria jsonb not null default '{}'::jsonb check (jsonb_typeof(criteria) = 'object'),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.user_achievements (
  challenge_id uuid not null,
  user_id uuid not null,
  achievement_id uuid not null references public.achievements(id) on delete restrict,
  unlocked_at timestamptz not null default now(),
  source_score_event_id uuid references public.score_events(id) on delete restrict,
  primary key (challenge_id, user_id, achievement_id),
  constraint user_achievements_participant_fk
    foreign key (challenge_id, user_id)
    references public.challenge_members(challenge_id, user_id) on delete restrict
);

create table public.xp_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete restrict,
  event_type text not null check (char_length(btrim(event_type)) between 1 and 80),
  xp_amount integer not null check (xp_amount > 0),
  source_type text not null check (char_length(btrim(source_type)) between 1 and 80),
  source_id uuid,
  idempotency_key text not null unique check (char_length(btrim(idempotency_key)) between 1 and 128),
  created_at timestamptz not null default now()
);

create table public.user_privacy_settings (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  show_financial_values boolean not null default false,
  consented_at timestamptz,
  revoked_at timestamptz,
  updated_at timestamptz not null default now(),
  constraint user_privacy_consent_state_check check (
    (show_financial_values and consented_at is not null and revoked_at is null)
    or not show_financial_values
  )
);

create table public.feed_posts (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete restrict,
  challenge_id uuid,
  author_id uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  kind public.feed_post_kind not null default 'text',
  body text not null check (char_length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint feed_posts_challenge_group_fk
    foreign key (challenge_id, group_id)
    references public.challenges(id, group_id) on delete restrict
);

create table public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.feed_posts(id) on delete restrict,
  author_id uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  body text not null check (char_length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.reactions (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.feed_posts(id) on delete restrict,
  user_id uuid not null default auth.uid() references public.profiles(id) on delete restrict,
  reaction text not null check (char_length(btrim(reaction)) between 1 and 32),
  created_at timestamptz not null default now(),
  constraint reactions_unique_per_user unique (post_id, user_id, reaction)
);

create index group_members_user_group_active_idx
  on public.group_members (user_id, group_id) where left_at is null;
create index group_members_group_role_active_idx
  on public.group_members (group_id, role) where left_at is null;
create index groups_created_by_created_at_idx on public.groups (created_by, created_at desc);
create index challenges_group_status_dates_idx on public.challenges (group_id, status, starts_at, ends_at);
create index challenge_members_user_joined_idx on public.challenge_members (user_id, joined_at desc);
create index transactions_challenge_user_occurred_idx
  on public.transactions (challenge_id, user_id, occurred_at desc);
create index score_events_challenge_user_created_idx
  on public.score_events (challenge_id, user_id, created_at desc);
create index user_achievements_user_unlocked_idx on public.user_achievements (user_id, unlocked_at desc);
create index xp_events_user_created_idx on public.xp_events (user_id, created_at desc);
create index feed_posts_group_created_idx on public.feed_posts (group_id, created_at desc);
create index comments_post_created_idx on public.comments (post_id, created_at);
create index reactions_post_created_idx on public.reactions (post_id, created_at);

-- SECURITY DEFINER helpers avoid recursive RLS checks on relationship tables.
-- They use an empty search_path and fully qualified object names.
create or replace function private.is_group_member(p_group_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $function$
  select exists (
    select 1 from public.group_members as gm
    where gm.group_id = p_group_id
      and gm.user_id = (select auth.uid())
      and gm.left_at is null
  );
$function$;

create or replace function private.is_group_manager(p_group_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $function$
  select exists (
    select 1 from public.group_members as gm
    where gm.group_id = p_group_id
      and gm.user_id = (select auth.uid())
      and gm.left_at is null
      and gm.role in ('owner'::public.group_member_role, 'admin'::public.group_member_role)
  );
$function$;

create or replace function private.can_access_challenge(p_challenge_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $function$
  select exists (
    select 1 from public.challenges as c
    where c.id = p_challenge_id and private.is_group_member(c.group_id)
  );
$function$;

create or replace function private.can_manage_challenge(p_challenge_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $function$
  select exists (
    select 1 from public.challenges as c
    where c.id = p_challenge_id and private.is_group_manager(c.group_id)
  );
$function$;

create or replace function private.can_join_challenge(p_challenge_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $function$
  select exists (
    select 1 from public.challenges as c
    where c.id = p_challenge_id
      and c.status <> 'completed'::public.challenge_status
      and c.ends_at > now()
      and private.is_group_member(c.group_id)
  );
$function$;

create or replace function private.can_access_feed_post(p_post_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $function$
  select exists (
    select 1 from public.feed_posts as fp
    where fp.id = p_post_id and private.is_group_member(fp.group_id)
  );
$function$;

create or replace function private.set_updated_at()
returns trigger language plpgsql set search_path = ''
as $function$
begin
  new.updated_at := pg_catalog.now();
  return new;
end;
$function$;

create or replace function private.handle_new_auth_user()
returns trigger language plpgsql security definer set search_path = ''
as $function$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(nullif(pg_catalog.btrim(new.raw_user_meta_data ->> 'display_name'), ''), 'Novo poupador')
  )
  on conflict (id) do nothing;
  insert into public.user_privacy_settings (user_id)
  values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$function$;

create or replace function private.add_group_owner_membership()
returns trigger language plpgsql security definer set search_path = ''
as $function$
begin
  insert into public.group_members (group_id, user_id, role)
  values (new.id, new.created_by, 'owner'::public.group_member_role);
  return new;
end;
$function$;

create or replace function private.audit_privacy_consent()
returns trigger language plpgsql set search_path = ''
as $function$
begin
  if new.show_financial_values and not old.show_financial_values then
    new.consented_at := pg_catalog.clock_timestamp();
    new.revoked_at := null;
  elsif not new.show_financial_values and old.show_financial_values then
    new.revoked_at := pg_catalog.clock_timestamp();
  end if;
  new.updated_at := pg_catalog.now();
  return new;
end;
$function$;

create trigger profiles_set_updated_at before update on public.profiles
for each row execute function private.set_updated_at();
create trigger groups_set_updated_at before update on public.groups
for each row execute function private.set_updated_at();
create trigger challenges_set_updated_at before update on public.challenges
for each row execute function private.set_updated_at();
create trigger feed_posts_set_updated_at before update on public.feed_posts
for each row execute function private.set_updated_at();
create trigger comments_set_updated_at before update on public.comments
for each row execute function private.set_updated_at();
create trigger auth_user_created_profile after insert on auth.users
for each row execute function private.handle_new_auth_user();
create trigger groups_add_owner_membership after insert on public.groups
for each row execute function private.add_group_owner_membership();
create trigger privacy_settings_audit_consent before update on public.user_privacy_settings
for each row execute function private.audit_privacy_consent();

revoke all on all tables in schema public from anon, authenticated;
grant usage on schema public to authenticated;
alter default privileges in schema public revoke all on tables from anon, authenticated;

grant select on public.profiles to authenticated;
grant update (display_name, avatar_url) on public.profiles to authenticated;
grant select, insert (name, description), update (name, description) on public.groups to authenticated;
grant select on public.group_members to authenticated;
grant select, insert (
  group_id, name, description, goal_amount_cents, starts_at, ends_at, timezone_name
), update (name, description) on public.challenges to authenticated;
grant select on public.challenge_rules to authenticated;
grant select, insert (challenge_id) on public.challenge_members to authenticated;
grant select on public.transactions to authenticated;
grant select on public.challenge_scores to authenticated;
grant select on public.score_events to authenticated;
grant select on public.achievements to authenticated;
grant select on public.user_achievements to authenticated;
grant select on public.xp_events to authenticated;
grant select, update (show_financial_values) on public.user_privacy_settings to authenticated;
grant select, insert (group_id, challenge_id, kind, body), update (body), delete
  on public.feed_posts to authenticated;
grant select, insert (post_id, body), update (body), delete on public.comments to authenticated;
grant select, insert (post_id, reaction), delete on public.reactions to authenticated;

revoke all on function private.is_group_member(uuid) from public, anon;
revoke all on function private.is_group_manager(uuid) from public, anon;
revoke all on function private.can_access_challenge(uuid) from public, anon;
revoke all on function private.can_manage_challenge(uuid) from public, anon;
revoke all on function private.can_join_challenge(uuid) from public, anon;
revoke all on function private.can_access_feed_post(uuid) from public, anon;
revoke all on function private.set_updated_at() from public, anon, authenticated;
revoke all on function private.handle_new_auth_user() from public, anon, authenticated;
revoke all on function private.add_group_owner_membership() from public, anon, authenticated;
revoke all on function private.audit_privacy_consent() from public, anon, authenticated;

grant execute on function private.is_group_member(uuid) to authenticated;
grant execute on function private.is_group_manager(uuid) to authenticated;
grant execute on function private.can_access_challenge(uuid) to authenticated;
grant execute on function private.can_manage_challenge(uuid) to authenticated;
grant execute on function private.can_join_challenge(uuid) to authenticated;
grant execute on function private.can_access_feed_post(uuid) to authenticated;

alter table public.profiles enable row level security;
alter table public.groups enable row level security;
alter table public.group_members enable row level security;
alter table public.challenges enable row level security;
alter table public.challenge_rules enable row level security;
alter table public.challenge_members enable row level security;
alter table public.transactions enable row level security;
alter table public.challenge_scores enable row level security;
alter table public.score_events enable row level security;
alter table public.achievements enable row level security;
alter table public.user_achievements enable row level security;
alter table public.xp_events enable row level security;
alter table public.user_privacy_settings enable row level security;
alter table public.feed_posts enable row level security;
alter table public.comments enable row level security;
alter table public.reactions enable row level security;

create policy profiles_select_authenticated on public.profiles
for select to authenticated using (true);
create policy profiles_update_self on public.profiles
for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

create policy groups_select_members on public.groups
for select to authenticated using (private.is_group_member(id));
create policy groups_insert_self on public.groups
for insert to authenticated with check (created_by = (select auth.uid()));
create policy groups_update_managers on public.groups
for update to authenticated
using (private.is_group_manager(id))
with check (private.is_group_manager(id));

create policy group_members_select_members on public.group_members
for select to authenticated using (private.is_group_member(group_id));

create policy challenges_select_group_members on public.challenges
for select to authenticated using (private.is_group_member(group_id));
create policy challenges_insert_group_managers on public.challenges
for insert to authenticated
with check (created_by = (select auth.uid()) and private.is_group_manager(group_id));
create policy challenges_update_group_managers on public.challenges
for update to authenticated
using (private.is_group_manager(group_id))
with check (private.is_group_manager(group_id));

create policy challenge_rules_select_group_members on public.challenge_rules
for select to authenticated using (private.can_access_challenge(challenge_id));
create policy challenge_members_select_group_members on public.challenge_members
for select to authenticated using (private.can_access_challenge(challenge_id));
create policy challenge_members_insert_self on public.challenge_members
for insert to authenticated
with check (user_id = (select auth.uid()) and private.can_join_challenge(challenge_id));

create policy transactions_select_owner on public.transactions
for select to authenticated using (user_id = (select auth.uid()));
create policy challenge_scores_select_owner on public.challenge_scores
for select to authenticated using (user_id = (select auth.uid()));
create policy score_events_select_owner on public.score_events
for select to authenticated using (user_id = (select auth.uid()));
create policy achievements_select_authenticated on public.achievements
for select to authenticated using (true);
create policy user_achievements_select_challenge_group on public.user_achievements
for select to authenticated using (private.can_access_challenge(challenge_id));
create policy xp_events_select_owner on public.xp_events
for select to authenticated using (user_id = (select auth.uid()));

create policy privacy_settings_select_owner on public.user_privacy_settings
for select to authenticated using (user_id = (select auth.uid()));
create policy privacy_settings_update_owner on public.user_privacy_settings
for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy feed_posts_select_group_members on public.feed_posts
for select to authenticated using (private.is_group_member(group_id));
create policy feed_posts_insert_group_members on public.feed_posts
for insert to authenticated
with check (
  author_id = (select auth.uid())
  and private.is_group_member(group_id)
  and (challenge_id is null or private.can_access_challenge(challenge_id))
);
create policy feed_posts_update_own on public.feed_posts
for update to authenticated
using (author_id = (select auth.uid()) and private.is_group_member(group_id))
with check (author_id = (select auth.uid()) and private.is_group_member(group_id));
create policy feed_posts_delete_own on public.feed_posts
for delete to authenticated
using (author_id = (select auth.uid()) and private.is_group_member(group_id));

create policy comments_select_group_members on public.comments
for select to authenticated using (private.can_access_feed_post(post_id));
create policy comments_insert_group_members on public.comments
for insert to authenticated
with check (author_id = (select auth.uid()) and private.can_access_feed_post(post_id));
create policy comments_update_own on public.comments
for update to authenticated
using (author_id = (select auth.uid()) and private.can_access_feed_post(post_id))
with check (author_id = (select auth.uid()) and private.can_access_feed_post(post_id));
create policy comments_delete_own on public.comments
for delete to authenticated
using (author_id = (select auth.uid()) and private.can_access_feed_post(post_id));

create policy reactions_select_group_members on public.reactions
for select to authenticated using (private.can_access_feed_post(post_id));
create policy reactions_insert_group_members on public.reactions
for insert to authenticated
with check (user_id = (select auth.uid()) and private.can_access_feed_post(post_id));
create policy reactions_delete_own on public.reactions
for delete to authenticated
using (user_id = (select auth.uid()) and private.can_access_feed_post(post_id));

comment on table public.transactions is
  'Append-oriented financial ledger. Authenticated clients have SELECT on own rows only; writes must use trusted transactional backend operations.';
comment on table public.challenge_scores is
  'Rebuildable projection. Raw amount and score rows are visible only to the owning participant; leaderboard exposure must use a privacy-aware endpoint.';
comment on table public.user_privacy_settings is
  'Financial values are hidden by default. Consent timestamps are maintained by a trigger and revocation disables future disclosure.';
comment on column public.challenges.timezone_name is
  'IANA timezone for civil-day rules; nullable until the product owner confirms how challenge timezone is selected.';
