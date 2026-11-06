-- NEXO, fase 2 (continuación): tarjetas de crédito y transferencias entre
-- cuentas del hogar.
--
-- Tarjetas: su saldo es negativo cuando se debe (deuda de $1.500.000 =
-- saldo de −$1.500.000). Una compra con la tarjeta es un gasto en la
-- tarjeta (sube la deuda); pagarla desde otra cuenta es una transferencia
-- (baja la deuda) y no cuenta como gasto, así lo gastado no se cuenta dos
-- veces. Lo mismo al mover plata entre cuentas propias: no es ingreso ni
-- gasto.

-- Cupo de las tarjetas ------------------------------------------------------------

alter table public.financial_accounts
  add column credit_limit_cents bigint
    check (credit_limit_cents is null or credit_limit_cents >= 0);

-- Los dos lados de una transferencia comparten transfer_id.
alter table public.transactions add column transfer_id uuid;
create index transactions_transfer on public.transactions (transfer_id)
  where transfer_id is not null;

-- Funciones nuevas ------------------------------------------------------------------
-- Errores nuevos: same_account.

-- Cupo de una tarjeta del hogar (nulo para quitarlo).
create function public.set_credit_limit(
  p_account_id uuid,
  p_limit_cents bigint
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
begin
  if account.kind <> 'credit_card' then
    raise exception 'invalid_type';
  end if;
  if p_limit_cents is not null and p_limit_cents < 0 then
    raise exception 'invalid_amount';
  end if;
  update public.financial_accounts set credit_limit_cents = p_limit_cents
  where id = account.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'credit_limit_set', jsonb_build_object(
    'account_id', account.id, 'limit_cents', p_limit_cents
  ));
end;
$$;

-- Mueve plata entre dos cuentas del hogar (también pagar una tarjeta). Crea
-- dos movimientos de tipo transfer, salida y entrada, con el mismo
-- transfer_id. Con la misma clave de idempotencia devuelve la que ya existe.
create function public.create_transfer(
  p_from_account_id uuid,
  p_to_account_id uuid,
  p_amount_cents bigint,
  p_occurred_on date,
  p_description text,
  p_note text,
  p_idempotency_key text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  source_account public.financial_accounts :=
    public.household_account(p_from_account_id);
  target_account public.financial_accounts :=
    public.household_account(p_to_account_id);
  description text := trim(coalesce(p_description, ''));
  existing uuid;
  tid uuid := gen_random_uuid();
  out_id uuid;
begin
  if source_account.id = target_account.id then
    raise exception 'same_account';
  end if;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  if p_occurred_on is null or p_occurred_on > public.bogota_today() then
    raise exception 'invalid_date';
  end if;
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 100 then
    raise exception 'invalid_idempotency_key';
  end if;

  select t.transfer_id into existing from public.transactions t
  where t.household_id = source_account.household_id
    and t.idempotency_key = 'transfer:' || p_idempotency_key || ':out';
  if existing is not null then
    return existing;
  end if;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    classification, created_by, transfer_id
  ) values (
    source_account.household_id, source_account.id, 'manual',
    'transfer:' || p_idempotency_key || ':out', left(description, 500),
    public.normalize_merchant(description), p_amount_cents, 'transfer', 'out',
    p_occurred_on, 'user', uid, tid
  )
  returning id into out_id;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    classification, created_by, transfer_id
  ) values (
    source_account.household_id, target_account.id, 'manual',
    'transfer:' || p_idempotency_key || ':in', left(description, 500),
    public.normalize_merchant(description), p_amount_cents, 'transfer', 'in',
    p_occurred_on, 'user', uid, tid
  );

  if char_length(trim(coalesce(p_note, ''))) > 0 then
    insert into public.transaction_annotations
      (transaction_id, household_id, note, updated_by)
    select t.id, source_account.household_id, left(trim(p_note), 500), uid
    from public.transactions t where t.transfer_id = tid;
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (source_account.household_id, uid, 'transfer_created', jsonb_build_object(
    'transfer_id', tid, 'from', source_account.id, 'to', target_account.id,
    'amount_cents', p_amount_cents
  ));
  return tid;
end;
$$;

-- Funciones que cambian -------------------------------------------------------------

-- Crear una cuenta acepta ahora el cupo (solo tarjetas). Cambia la firma:
-- se borra la anterior.
drop function public.create_account(text, text, public.account_kind, bigint);

create function public.create_account(
  p_name text,
  p_institution text,
  p_kind public.account_kind,
  p_balance_cents bigint,
  p_credit_limit_cents bigint default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  aid uuid;
begin
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60
    or char_length(trim(coalesce(p_institution, ''))) > 60 then
    raise exception 'invalid_name';
  end if;
  if p_balance_cents is null
    or (p_credit_limit_cents is not null and p_credit_limit_cents < 0) then
    raise exception 'invalid_amount';
  end if;
  if p_credit_limit_cents is not null and p_kind <> 'credit_card' then
    raise exception 'invalid_type';
  end if;

  insert into public.financial_accounts (
    household_id, name, institution, kind, credit_limit_cents,
    owner_user_id, created_by
  ) values (
    hid, trim(p_name), trim(coalesce(p_institution, '')), p_kind,
    p_credit_limit_cents, uid, uid
  )
  returning id into aid;

  insert into public.balance_snapshots
    (household_id, account_id, balance_cents, created_by)
  values (hid, aid, p_balance_cents, uid);

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'account_created', jsonb_build_object(
    'account_id', aid, 'balance_cents', p_balance_cents,
    'credit_limit_cents', p_credit_limit_cents
  ));
  return aid;
end;
$$;


-- Una transferencia no lleva categoría: no es ingreso ni gasto.
create or replace function public.annotate_transaction(
  p_transaction_id uuid,
  p_category text,
  p_note text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if p_category is not null and (
    tx.type = 'transfer'
    or public.category_kind(p_category)
      is distinct from (case tx.direction when 'in' then 'income' else 'expense' end)
  ) then
    raise exception 'invalid_category';
  end if;

  insert into public.transaction_annotations
    (transaction_id, household_id, category, note, updated_by)
  values (tx.id, hid, p_category, left(trim(coalesce(p_note, '')), 500), uid)
  on conflict (transaction_id) do update
    set category = excluded.category,
        note = excluded.note,
        updated_by = excluded.updated_by,
        updated_at = clock_timestamp();

  if p_category is not null and tx.merchant_normalized <> '' then
    insert into public.classification_rules
      (household_id, merchant_key, category, updated_by)
    values (hid, tx.merchant_normalized, p_category, uid)
    on conflict (household_id, merchant_key) do update
      set category = excluded.category,
          updated_by = excluded.updated_by,
          updated_at = clock_timestamp();

    update public.transactions t
    set category = p_category, classification = 'history'
    where t.household_id = hid
      and t.merchant_normalized = tx.merchant_normalized
      and t.direction = tx.direction
      and t.type <> 'transfer'
      and t.id <> tx.id
      and not exists (
        select 1 from public.transaction_annotations a
        where a.transaction_id = t.id and a.category is not null
      );
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_annotated', jsonb_build_object(
    'transaction_id', tx.id, 'category', p_category
  ));
end;
$$;

-- Anular una transferencia anula sus dos lados.
create or replace function public.reverse_transaction(p_transaction_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.source <> 'manual' or tx.status <> 'posted' then
    raise exception 'not_reversible';
  end if;

  update public.transactions t
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where t.household_id = hid
    and (t.id = tx.id or (tx.transfer_id is not null and t.transfer_id = tx.transfer_id))
    and t.status = 'posted';

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_reversed', jsonb_build_object(
    'transaction_id', tx.id, 'transfer_id', tx.transfer_id,
    'amount_cents', tx.amount_cents
  ));
end;
$$;

-- Ahora devuelve también transfer_id (cambian las columnas: hay que
-- borrarla y crearla).
drop function public.household_transactions(int);

create function public.household_transactions(p_limit int default 500)
returns table (
  id uuid,
  account_id uuid,
  source public.transaction_source,
  description text,
  merchant text,
  amount_cents bigint,
  currency text,
  type public.transaction_type,
  direction public.transaction_direction,
  occurred_on date,
  status public.transaction_status,
  category text,
  category_by_user boolean,
  classification public.classification_status,
  note text,
  created_at timestamptz,
  created_by uuid,
  transfer_id uuid
)
language sql
stable
security definer
set search_path = ''
as $$
  select t.id, t.account_id, t.source, t.description_original,
    t.merchant_normalized, t.amount_cents, t.currency, t.type, t.direction,
    t.occurred_on, t.status, coalesce(a.category, t.category),
    a.category is not null,
    case when a.category is not null then 'user'::public.classification_status
      else t.classification end,
    coalesce(a.note, ''), t.created_at, t.created_by, t.transfer_id
  from public.transactions t
  left join public.transaction_annotations a on a.transaction_id = t.id
  where t.household_id = public.current_household_id()
  order by t.occurred_on desc, t.created_at desc
  limit least(greatest(coalesce(p_limit, 500), 1), 2000);
$$;

-- Resumen con el cupo de las tarjetas y los totales separados: disponible
-- (cuentas que no son tarjeta), deuda de tarjetas y neto (disponible menos
-- deuda, igual que total_cents).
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
      a.credit_limit_cents,
      ls.balance_cents as confirmed_cents, ls.recorded_at as confirmed_at,
      coalesce(ls.balance_cents, 0) + coalesce((
        select sum(public.signed_cents(t.direction, t.amount_cents))
        from public.transactions t
        where t.account_id = a.id and t.status = 'posted'
          and (
            t.occurred_on > (ls.recorded_at at time zone 'America/Bogota')::date
            or (
              t.occurred_on = (ls.recorded_at at time zone 'America/Bogota')::date
              and t.created_at > ls.recorded_at
            )
          )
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

revoke execute on function public.create_account(
  text, text, public.account_kind, bigint, bigint
) from public, anon;
grant execute on function public.create_account(
  text, text, public.account_kind, bigint, bigint
) to authenticated;
revoke execute on function public.set_credit_limit(uuid, bigint) from public, anon;
revoke execute on function public.create_transfer(
  uuid, uuid, bigint, date, text, text, text
) from public, anon;
revoke execute on function public.household_transactions(int) from public, anon;
grant execute on function public.set_credit_limit(uuid, bigint) to authenticated;
grant execute on function public.create_transfer(
  uuid, uuid, bigint, date, text, text, text
) to authenticated;
grant execute on function public.household_transactions(int) to authenticated;
