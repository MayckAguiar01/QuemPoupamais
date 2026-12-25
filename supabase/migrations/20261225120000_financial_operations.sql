-- Phase 3: authenticated, atomic and idempotent financial operations.
-- All monetary values remain integer cents. Clients never write the ledger directly.

create or replace function private.record_financial_transaction(
  p_challenge_id uuid,
  p_amount_cents bigint,
  p_idempotency_key uuid,
  p_occurred_at timestamptz,
  p_description text,
  p_type public.transaction_type
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid;
  v_challenge public.challenges%rowtype;
  v_existing public.transactions%rowtype;
  v_transaction_id uuid;
  v_balance_cents numeric;
  v_description text;
  v_now timestamptz := pg_catalog.clock_timestamp();
begin
  v_user_id := auth.uid();

  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  if p_challenge_id is null
    or p_idempotency_key is null
    or p_amount_cents is null
    or p_amount_cents <= 0
    or p_occurred_at is null then
    raise exception 'Invalid financial transaction arguments' using errcode = '22023';
  end if;

  if p_description is not null and pg_catalog.char_length(p_description) > 500 then
    raise exception 'Description must contain at most 500 characters' using errcode = '22023';
  end if;

  v_description := pg_catalog.nullif(pg_catalog.btrim(p_description), '');

  -- Fast path: a retry must remain idempotent even if the challenge has since ended.
  select t.* into v_existing
  from public.transactions as t
  where t.idempotency_key = p_idempotency_key;

  if found then
    if v_existing.user_id = v_user_id
      and v_existing.challenge_id = p_challenge_id
      and v_existing.type = p_type
      and v_existing.amount_cents = p_amount_cents
      and v_existing.occurred_at = p_occurred_at
      and v_existing.description is not distinct from v_description
      and v_existing.status = 'posted'::public.transaction_status then
      return v_existing.id;
    end if;

    raise exception 'Idempotency key already used with a different request'
      using errcode = '22023';
  end if;

  if p_occurred_at < v_now - interval '24 hours' or p_occurred_at > v_now then
    raise exception 'Occurrence time must be within the previous 24 hours'
      using errcode = '22023';
  end if;

  -- A shared lock prevents challenge state/window changes during this operation.
  select c.* into v_challenge
  from public.challenges as c
  where c.id = p_challenge_id
  for share;

  if not found or v_challenge.status <> 'active'::public.challenge_status then
    raise exception 'Challenge is not active or does not exist' using errcode = 'P0001';
  end if;

  if p_occurred_at < v_challenge.starts_at or p_occurred_at > v_challenge.ends_at then
    raise exception 'Occurrence time is outside the challenge period'
      using errcode = '22023';
  end if;

  -- Serializes every deposit/withdrawal for this participant in this challenge.
  perform 1
  from public.challenge_members as cm
  where cm.challenge_id = p_challenge_id
    and cm.user_id = v_user_id
  for update;

  if not found then
    raise exception 'User is not a participant in this challenge' using errcode = '42501';
  end if;

  -- Re-check after acquiring the participant lock to serialize concurrent retries.
  select t.* into v_existing
  from public.transactions as t
  where t.idempotency_key = p_idempotency_key;

  if found then
    if v_existing.user_id = v_user_id
      and v_existing.challenge_id = p_challenge_id
      and v_existing.type = p_type
      and v_existing.amount_cents = p_amount_cents
      and v_existing.occurred_at = p_occurred_at
      and v_existing.description is not distinct from v_description
      and v_existing.status = 'posted'::public.transaction_status then
      return v_existing.id;
    end if;

    raise exception 'Idempotency key already used with a different request'
      using errcode = '22023';
  end if;

  if p_type = 'withdrawal'::public.transaction_type then
    select pg_catalog.coalesce(
      pg_catalog.sum(
        case
          when t.type = 'deposit'::public.transaction_type then t.amount_cents
          else -t.amount_cents
        end
      ),
      0
    )
    into v_balance_cents
    from public.transactions as t
    where t.challenge_id = p_challenge_id
      and t.user_id = v_user_id
      and t.status = 'posted'::public.transaction_status;

    if p_amount_cents::numeric > v_balance_cents then
      raise exception 'Withdrawal exceeds available balance' using errcode = 'P0001';
    end if;
  end if;

  insert into public.transactions (
    challenge_id,
    user_id,
    type,
    amount_cents,
    occurred_at,
    description,
    idempotency_key
  )
  values (
    p_challenge_id,
    v_user_id,
    p_type,
    p_amount_cents,
    p_occurred_at,
    v_description,
    p_idempotency_key
  )
  on conflict (idempotency_key) do nothing
  returning id into v_transaction_id;

  if v_transaction_id is not null then
    return v_transaction_id;
  end if;

  -- Covers a key collision from another participant operating concurrently.
  select t.* into v_existing
  from public.transactions as t
  where t.idempotency_key = p_idempotency_key;

  if found
    and v_existing.user_id = v_user_id
    and v_existing.challenge_id = p_challenge_id
    and v_existing.type = p_type
    and v_existing.amount_cents = p_amount_cents
    and v_existing.occurred_at = p_occurred_at
    and v_existing.description is not distinct from v_description
    and v_existing.status = 'posted'::public.transaction_status then
    return v_existing.id;
  end if;

  raise exception 'Idempotency key already used with a different request'
    using errcode = '22023';
end;
$function$;

create or replace function public.record_deposit(
  p_challenge_id uuid,
  p_amount_cents bigint,
  p_idempotency_key uuid,
  p_occurred_at timestamptz default pg_catalog.clock_timestamp(),
  p_description text default null
)
returns uuid
language sql
security definer
set search_path = ''
as $function$
  select private.record_financial_transaction(
    p_challenge_id,
    p_amount_cents,
    p_idempotency_key,
    p_occurred_at,
    p_description,
    'deposit'::public.transaction_type
  );
$function$;

create or replace function public.record_withdrawal(
  p_challenge_id uuid,
  p_amount_cents bigint,
  p_idempotency_key uuid,
  p_occurred_at timestamptz default pg_catalog.clock_timestamp(),
  p_description text default null
)
returns uuid
language sql
security definer
set search_path = ''
as $function$
  select private.record_financial_transaction(
    p_challenge_id,
    p_amount_cents,
    p_idempotency_key,
    p_occurred_at,
    p_description,
    'withdrawal'::public.transaction_type
  );
$function$;

revoke all on function private.record_financial_transaction(
  uuid, bigint, uuid, timestamptz, text, public.transaction_type
) from public, anon, authenticated;
revoke all on function public.record_deposit(uuid, bigint, uuid, timestamptz, text)
  from public, anon;
revoke all on function public.record_withdrawal(uuid, bigint, uuid, timestamptz, text)
  from public, anon;

grant execute on function public.record_deposit(uuid, bigint, uuid, timestamptz, text)
  to authenticated;
grant execute on function public.record_withdrawal(uuid, bigint, uuid, timestamptz, text)
  to authenticated;

comment on function public.record_deposit(uuid, bigint, uuid, timestamptz, text) is
  'Atomically records an authenticated participant deposit in integer cents. Supports idempotency and a 24-hour occurrence window.';
comment on function public.record_withdrawal(uuid, bigint, uuid, timestamptz, text) is
  'Atomically records an authenticated participant withdrawal after locking the participant row and validating the posted ledger balance.';
