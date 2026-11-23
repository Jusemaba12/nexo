-- NEXO, fase 3: movimientos desde las alertas por correo del banco
-- (especificación §12.1, ADR-002).
--
-- Un script de Google Apps Script en el Gmail del titular envía las alertas a
-- la función `bank-ingest` con una clave propia (aquí solo su hash SHA-256).
-- La función lee cada correo con un lector determinista por banco y llama a
-- `ingest_bank_email`, que guarda el correo y, si sabe a qué cuenta va, crea
-- el movimiento. Lo que no se pudo leer o no tiene cuenta queda en la
-- bandeja de revisión. Un correo es un movimiento: la clave de idempotencia
-- es el id del mensaje.

-- Cambios en tablas ------------------------------------------------------------------

-- Últimos 4 dígitos de la cuenta y de sus tarjetas débito: con ellos se sabe
-- a qué cuenta va cada alerta («*1234», «T.Deb *5678»).
alter table public.financial_accounts
  add column match_digits text[] not null default '{}'
    check (
      cardinality(match_digits) <= 10
      and array_to_string(match_digits, ',') ~ '^([0-9]{4}(,[0-9]{4})*)?$'
    );

-- Hora exacta del movimiento cuando la fuente la trae (las alertas sí). El
-- saldo conciliado la usa para saber si un movimiento va antes o después
-- del último saldo confirmado.
alter table public.transactions add column occurred_at timestamptz;

create table public.email_sync_keys (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  key_hash text not null unique check (key_hash ~ '^[0-9a-f]{64}$'),
  created_at timestamptz not null default now(),
  last_used_at timestamptz,
  revoked_at timestamptz
);

-- Una clave activa por persona: crear otra revoca la anterior.
create unique index email_sync_keys_one_active
  on public.email_sync_keys (user_id) where revoked_at is null;

create table public.bank_emails (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  sync_key_id uuid references public.email_sync_keys on delete set null,
  message_id text not null check (char_length(message_id) between 1 and 200),
  sender text not null check (char_length(sender) <= 200),
  received_at timestamptz not null,
  -- Solo la frase del movimiento, no el correo entero (minimización, §16).
  sentence text not null default '' check (char_length(sentence) <= 700),
  parsed jsonb,
  status text not null
    check (status in ('posted', 'unparsed', 'no_account', 'ignored')),
  transaction_id uuid references public.transactions on delete set null,
  resolved_by uuid references auth.users on delete set null,
  resolved_at timestamptz,
  created_at timestamptz not null default clock_timestamp(),
  unique (household_id, message_id)
);

create index bank_emails_pending
  on public.bank_emails (household_id, received_at desc)
  where status in ('unparsed', 'no_account');

alter table public.email_sync_keys enable row level security;
alter table public.bank_emails enable row level security;

create policy "bank_emails: miembros"
  on public.bank_emails for select to authenticated
  using (public.is_household_member(household_id));

-- Las claves no se leen desde la app (ni su hash): solo con email_sync_status.
revoke all on public.email_sync_keys from anon, authenticated;
revoke insert, update, delete on public.bank_emails from anon, authenticated;
revoke all on public.bank_emails from anon;

-- Ayudantes --------------------------------------------------------------------------

-- Valida lo que devolvió el lector: importe entero positivo, sentido y hora.
create function public.valid_parsed_movement(p jsonb)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
begin
  return p is not null
    and jsonb_typeof(p -> 'amount_cents') = 'number'
    and (p ->> 'amount_cents') ~ '^[1-9][0-9]{0,15}$'
    and p ->> 'direction' in ('in', 'out')
    and (p ->> 'occurred_at')::timestamptz is not null
    and char_length(coalesce(p ->> 'description', '')) <= 500;
exception when others then
  return false;
end;
$$;

-- Crea el movimiento de un correo ya guardado. Solo la llaman las funciones
-- de abajo, que ya comprobaron el hogar y la cuenta.
create function public.post_bank_email(
  p_email public.bank_emails,
  p_account_id uuid,
  p_actor uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  p jsonb := p_email.parsed;
  direction public.transaction_direction := (p ->> 'direction')::public.transaction_direction;
  occurred timestamptz := (p ->> 'occurred_at')::timestamptz;
  counterparty text := coalesce(p ->> 'counterparty', '');
  merchant text;
  auto_category text;
  auto_how public.classification_status := 'unclassified';
  key text := 'email:' || p_email.message_id;
  tid uuid;
begin
  if (occurred at time zone 'America/Bogota')::date > public.bogota_today() + 1 then
    raise exception 'invalid_date';
  end if;

  select t.id into tid from public.transactions t
  where t.household_id = p_email.household_id and t.idempotency_key = key;
  if tid is not null then
    return tid;
  end if;

  -- Comercio para clasificar y aprender: el nombre, o el número de destino
  -- en las transferencias a cuentas (cada destino aprende por separado).
  merchant := case
    when counterparty ~ '^\*[0-9]+$' then 'cuenta ' || substr(counterparty, 2)
    when p ->> 'kind' = 'withdrawal' then 'retiro'
    else public.normalize_merchant(counterparty)
  end;

  select c.category, c.classification into auto_category, auto_how
  from public.classify_merchant(p_email.household_id, merchant, direction) c;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, external_id,
    description_original, merchant_normalized, amount_cents, type, direction,
    occurred_on, occurred_at, category, classification, created_by
  ) values (
    p_email.household_id, p_account_id, 'email_alert', key, p_email.message_id,
    left(coalesce(p ->> 'description', ''), 500), merchant,
    (p ->> 'amount_cents')::bigint,
    case direction when 'in' then 'income' else 'expense' end::public.transaction_type,
    direction, (occurred at time zone 'America/Bogota')::date, occurred,
    auto_category, coalesce(auto_how, 'unclassified'), p_actor
  )
  returning id into tid;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (p_email.household_id, p_actor, 'transaction_created', jsonb_build_object(
    'transaction_id', tid, 'source', 'email_alert', 'bank_email_id', p_email.id,
    'amount_cents', (p ->> 'amount_cents')::bigint
  ));
  return tid;
end;
$$;

-- Funciones para la app ----------------------------------------------------------------
-- Errores nuevos: invalid_digits, digits_in_use, invalid_key, email_not_found,
-- not_pending, not_convertible.

-- Últimos 4 dígitos de la cuenta y sus tarjetas débito. Unos dígitos solo
-- pueden ser de una cuenta del hogar.
create function public.set_account_digits(p_account_id uuid, p_digits text[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
  digits text[];
begin
  select coalesce(array_agg(distinct trim(d) order by trim(d)), '{}')
  into digits
  from unnest(coalesce(p_digits, '{}')) d
  where trim(d) <> '';
  if cardinality(digits) > 10 or exists (
    select 1 from unnest(digits) d where d !~ '^[0-9]{4}$'
  ) then
    raise exception 'invalid_digits';
  end if;
  if exists (
    select 1 from public.financial_accounts a
    where a.household_id = account.household_id and a.id <> account.id
      and a.archived_at is null and a.match_digits && digits
  ) then
    raise exception 'digits_in_use';
  end if;

  update public.financial_accounts a set match_digits = digits
  where a.id = account.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'account_digits_set', jsonb_build_object(
    'account_id', account.id, 'count', cardinality(digits)
  ));
end;
$$;

-- Clave nueva para el script de Gmail de quien llama. Se devuelve una sola
-- vez; aquí solo queda el hash. La anterior deja de servir.
create function public.create_email_sync_key()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  plain text := 'nexo_' || encode(extensions.gen_random_bytes(24), 'hex');
begin
  update public.email_sync_keys k set revoked_at = now()
  where k.user_id = uid and k.revoked_at is null;

  insert into public.email_sync_keys (household_id, user_id, key_hash)
  values (hid, uid, encode(extensions.digest(plain, 'sha256'), 'hex'));

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'email_sync_key_created', '{}'::jsonb);
  return plain;
end;
$$;

create function public.revoke_email_sync_key()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  update public.email_sync_keys k set revoked_at = now()
  where k.user_id = uid and k.revoked_at is null;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'email_sync_key_revoked', '{}'::jsonb);
end;
$$;

-- Estado del correo del banco: la clave de quien llama, cuándo llegó el
-- último correo al hogar y cuántos esperan revisión.
create function public.email_sync_status()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  mine as (
    select k.created_at, k.last_used_at
    from public.email_sync_keys k
    where k.user_id = (select auth.uid()) and k.revoked_at is null
  )
  select jsonb_build_object(
    'has_key', exists (select 1 from mine),
    'key_created_at', (select created_at from mine),
    'last_used_at', (select last_used_at from mine),
    'household_has_key', exists (
      select 1 from public.email_sync_keys k, hid
      where k.household_id = hid.id and k.revoked_at is null
    ),
    'last_email_at', (
      select max(e.received_at) from public.bank_emails e, hid
      where e.household_id = hid.id
    ),
    'pending', (
      select count(*) from public.bank_emails e, hid
      where e.household_id = hid.id and e.status in ('unparsed', 'no_account')
    )
  );
$$;

-- Correos que esperan revisión, del más reciente al más antiguo.
create function public.pending_bank_emails()
returns table (
  id uuid,
  received_at timestamptz,
  sentence text,
  parsed jsonb,
  status text
)
language sql
stable
security definer
set search_path = ''
as $$
  select e.id, e.received_at, e.sentence, e.parsed, e.status
  from public.bank_emails e
  where e.household_id = public.current_household_id()
    and e.status in ('unparsed', 'no_account')
  order by e.received_at desc
  limit 200;
$$;

-- Asigna una cuenta a un correo leído que no la tenía y crea el movimiento.
-- NEXO aprende los dígitos del correo para la próxima vez.
create function public.resolve_bank_email(p_email_id uuid, p_account_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  account public.financial_accounts := public.household_account(p_account_id);
  email public.bank_emails;
  digits text;
  tid uuid;
begin
  select * into email from public.bank_emails e
  where e.id = p_email_id and e.household_id = hid
  for update;
  if email.id is null then
    raise exception 'email_not_found';
  end if;
  if email.status <> 'no_account' or not public.valid_parsed_movement(email.parsed) then
    raise exception 'not_pending';
  end if;

  digits := coalesce(email.parsed ->> 'account_digits', email.parsed ->> 'card_digits');
  if digits ~ '^[0-9]{4}$'
    and cardinality(account.match_digits) < 10
    and not exists (
      select 1 from public.financial_accounts a
      where a.household_id = hid and a.archived_at is null
        and digits = any(a.match_digits)
    ) then
    update public.financial_accounts a
    set match_digits = array_append(a.match_digits, digits)
    where a.id = account.id;
  end if;

  tid := public.post_bank_email(email, account.id, uid);
  update public.bank_emails e
  set status = 'posted', transaction_id = tid, resolved_by = uid,
    resolved_at = now()
  where e.id = email.id;
  return tid;
end;
$$;

create function public.ignore_bank_email(p_email_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  update public.bank_emails e
  set status = 'ignored', resolved_by = uid, resolved_at = now()
  where e.id = p_email_id and e.household_id = hid
    and e.status in ('unparsed', 'no_account');
  if not found then
    raise exception 'not_pending';
  end if;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'bank_email_ignored', jsonb_build_object('bank_email_id', p_email_id));
end;
$$;

-- «Fue entre nuestras cuentas»: un ingreso o gasto que en realidad fue mover
-- plata entre cuentas del hogar (p. ej. de Nu a Bancolombia). El original no
-- se edita: se anula y en su lugar queda una transferencia de dos partes,
-- que no es ingreso ni gasto (ADR-012).
create function public.convert_to_transfer(
  p_transaction_id uuid,
  p_other_account_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  other public.financial_accounts := public.household_account(p_other_account_id);
  tx public.transactions;
  tid uuid := gen_random_uuid();
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.status <> 'posted' or tx.type not in ('income', 'expense') then
    raise exception 'not_convertible';
  end if;
  if other.id = tx.account_id then
    raise exception 'same_account';
  end if;

  update public.transactions t
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where t.id = tx.id;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    occurred_at, classification, created_by, transfer_id
  ) values
    (hid, tx.account_id, 'manual', 'convert:' || tx.id || ':a',
      tx.description_original, tx.merchant_normalized, tx.amount_cents,
      'transfer', tx.direction, tx.occurred_on, tx.occurred_at, 'user', uid, tid),
    (hid, other.id, 'manual', 'convert:' || tx.id || ':b',
      tx.description_original, tx.merchant_normalized, tx.amount_cents,
      'transfer',
      case tx.direction when 'in' then 'out' else 'in' end::public.transaction_direction,
      tx.occurred_on, tx.occurred_at, 'user', uid, tid);

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_converted', jsonb_build_object(
    'transaction_id', tx.id, 'transfer_id', tid, 'other_account_id', other.id,
    'amount_cents', tx.amount_cents
  ));
  return tid;
end;
$$;

-- Función para bank-ingest (solo service_role) ----------------------------------------

-- Guarda un correo del banco y, si sabe la cuenta, crea su movimiento. La
-- cuenta sale de los dígitos del correo (cuenta o tarjeta débito) o, si el
-- correo solo dice el tipo («a tu cuenta AHORROS»), de la única cuenta de
-- ese tipo con dígitos configurados. Repetir el mismo mensaje no duplica.
create function public.ingest_bank_email(
  p_key_hash text,
  p_message_id text,
  p_sender text,
  p_received_at timestamptz,
  p_sentence text,
  p_parsed jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  sync public.email_sync_keys;
  email public.bank_emails;
  parsed jsonb := case when public.valid_parsed_movement(p_parsed) then p_parsed end;
  digits text;
  wanted_kind text;
  account_ids uuid[];
  tid uuid;
begin
  select * into sync from public.email_sync_keys k
  where k.key_hash = p_key_hash and k.revoked_at is null;
  if sync.id is null or not exists (
    select 1 from public.household_members m
    where m.user_id = sync.user_id and m.household_id = sync.household_id
      and m.status = 'active'
  ) then
    raise exception 'invalid_key';
  end if;
  update public.email_sync_keys k set last_used_at = now() where k.id = sync.id;

  select * into email from public.bank_emails e
  where e.household_id = sync.household_id and e.message_id = p_message_id;
  if email.id is not null then
    return jsonb_build_object('status', email.status, 'duplicate', true,
      'transaction_id', email.transaction_id);
  end if;

  if parsed is not null then
    digits := coalesce(parsed ->> 'account_digits', parsed ->> 'card_digits');
    wanted_kind := parsed ->> 'account_type';
    select array_agg(a.id) into account_ids
    from public.financial_accounts a
    where a.household_id = sync.household_id and a.archived_at is null
      and (
        (digits is not null and digits = any(a.match_digits))
        or (digits is null and wanted_kind in ('savings', 'checking')
          and a.kind::text = wanted_kind and cardinality(a.match_digits) > 0)
      );
  end if;

  insert into public.bank_emails (
    household_id, sync_key_id, message_id, sender, received_at, sentence,
    parsed, status
  ) values (
    sync.household_id, sync.id, left(p_message_id, 200), left(p_sender, 200),
    coalesce(p_received_at, now()), left(coalesce(p_sentence, ''), 700), parsed,
    case
      when parsed is null then 'unparsed'
      when cardinality(account_ids) = 1 then 'posted'
      else 'no_account'
    end
  )
  returning * into email;

  if email.status = 'posted' then
    tid := public.post_bank_email(email, account_ids[1], sync.user_id);
    update public.bank_emails e set transaction_id = tid where e.id = email.id;
  end if;

  return jsonb_build_object('status', email.status, 'duplicate', false,
    'transaction_id', tid);
end;
$$;

-- El saldo usa la hora exacta cuando la hay ----------------------------------------------

-- Igual que en 20261107000000_cards_transfers, con dos cambios: si el
-- movimiento trae occurred_at, cuenta cuando ocurrió después del último saldo
-- confirmado (una alerta que llega tarde no se suma a un saldo que ya la
-- incluía); y cada cuenta devuelve sus match_digits.
create or replace function public.financial_snapshot()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  today as (select public.bogota_today() as d),
  months as (
    select date_trunc('month', d)::date as this_start,
      (date_trunc('month', d) - interval '1 month')::date as prev_start
    from today
  ),
  last_snapshot as (
    select distinct on (s.account_id) s.account_id, s.balance_cents,
      s.recorded_at
    from public.balance_snapshots s, hid
    where s.household_id = hid.id
    order by s.account_id, s.recorded_at desc
  ),
  accounts as (
    select a.id, a.name, a.institution, a.kind, a.created_at,
      a.credit_limit_cents, a.match_digits,
      ls.balance_cents as confirmed_cents, ls.recorded_at as confirmed_at,
      coalesce(ls.balance_cents, 0) + coalesce((
        select sum(public.signed_cents(t.direction, t.amount_cents))
        from public.transactions t
        where t.account_id = a.id and t.status = 'posted'
          and case
            when t.occurred_at is not null then t.occurred_at > ls.recorded_at
            else
              t.occurred_on > (ls.recorded_at at time zone 'America/Bogota')::date
              or (
                t.occurred_on = (ls.recorded_at at time zone 'America/Bogota')::date
                and t.created_at > ls.recorded_at
              )
          end
      ), 0) as balance_cents
    from public.financial_accounts a
    join hid on a.household_id = hid.id
    left join last_snapshot ls on ls.account_id = a.id
    where a.archived_at is null
  ),
  month_totals as (
    select
      coalesce(sum(t.amount_cents) filter (
        where t.type = 'income' and t.occurred_on >= m.this_start), 0)
        as income_cents,
      coalesce(sum(case
        when t.type = 'expense' then t.amount_cents
        when t.type = 'refund' then -t.amount_cents end) filter (
        where t.occurred_on >= m.this_start), 0) as expense_cents,
      coalesce(sum(t.amount_cents) filter (
        where t.type = 'income' and t.occurred_on >= m.prev_start
          and t.occurred_on < m.this_start), 0) as prev_income_cents,
      coalesce(sum(case
        when t.type = 'expense' then t.amount_cents
        when t.type = 'refund' then -t.amount_cents end) filter (
        where t.occurred_on >= m.prev_start
          and t.occurred_on < m.this_start), 0) as prev_expense_cents
    from public.transactions t, hid, months m
    where t.household_id = hid.id and t.status = 'posted'
      and t.occurred_on >= m.prev_start
  ),
  by_category as (
    select coalesce(a.category, t.category, 'other_expense') as category,
      sum(case t.type when 'refund' then -t.amount_cents
        else t.amount_cents end) as cents
    from public.transactions t
    left join public.transaction_annotations a on a.transaction_id = t.id,
      hid, months m
    where t.household_id = hid.id and t.status = 'posted'
      and t.type in ('expense', 'refund')
      and t.occurred_on >= m.this_start
    group by 1
  )
  select jsonb_build_object(
    'today', (select d from today),
    'month_start', (select this_start from months),
    'accounts', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', id, 'name', name, 'institution', institution, 'kind', kind,
        'credit_limit_cents', credit_limit_cents,
        'match_digits', to_jsonb(match_digits),
        'confirmed_cents', confirmed_cents, 'confirmed_at', confirmed_at,
        'balance_cents', balance_cents
      ) order by created_at)
      from accounts
    ), '[]'::jsonb),
    'total_cents', coalesce((select sum(balance_cents) from accounts), 0),
    'available_cents', coalesce((
      select sum(balance_cents) from accounts where kind <> 'credit_card'
    ), 0),
    'credit_debt_cents', coalesce((
      select sum(-balance_cents) from accounts
      where kind = 'credit_card' and balance_cents < 0
    ), 0),
    'income_cents', (select income_cents from month_totals),
    'expense_cents', (select expense_cents from month_totals),
    'previous_income_cents', (select prev_income_cents from month_totals),
    'previous_expense_cents', (select prev_expense_cents from month_totals),
    'expense_by_category', coalesce((
      select jsonb_agg(jsonb_build_object('category', category, 'cents', cents)
        order by cents desc)
      from by_category where cents > 0
    ), '[]'::jsonb)
  );
$$;

-- Permisos ----------------------------------------------------------------------------

revoke execute on function public.valid_parsed_movement(jsonb) from public, anon, authenticated;
revoke execute on function public.post_bank_email(public.bank_emails, uuid, uuid)
  from public, anon, authenticated;
revoke execute on function public.ingest_bank_email(text, text, text, timestamptz, text, jsonb)
  from public, anon, authenticated;
grant execute on function public.ingest_bank_email(text, text, text, timestamptz, text, jsonb)
  to service_role;

revoke execute on function public.set_account_digits(uuid, text[]) from public, anon;
revoke execute on function public.create_email_sync_key() from public, anon;
revoke execute on function public.revoke_email_sync_key() from public, anon;
revoke execute on function public.email_sync_status() from public, anon;
revoke execute on function public.pending_bank_emails() from public, anon;
revoke execute on function public.resolve_bank_email(uuid, uuid) from public, anon;
revoke execute on function public.ignore_bank_email(uuid) from public, anon;
revoke execute on function public.convert_to_transfer(uuid, uuid) from public, anon;
grant execute on function public.set_account_digits(uuid, text[]) to authenticated;
grant execute on function public.create_email_sync_key() to authenticated;
grant execute on function public.revoke_email_sync_key() to authenticated;
grant execute on function public.email_sync_status() to authenticated;
grant execute on function public.pending_bank_emails() to authenticated;
grant execute on function public.resolve_bank_email(uuid, uuid) to authenticated;
grant execute on function public.ignore_bank_email(uuid) to authenticated;
grant execute on function public.convert_to_transfer(uuid, uuid) to authenticated;
