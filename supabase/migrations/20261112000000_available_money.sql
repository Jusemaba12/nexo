-- NEXO, fase 5, paso 1: ingresos esperados y dinero disponible
-- (especificación §11, §6.1).
--
-- Disponible = saldo de las cuentas que no son tarjeta
--   − comprometido (pagos fijos que vencen hasta el próximo ingreso
--     esperado, o en 30 días si no hay ninguno, con su 4x1000)
--   − reservado (lo ahorrado en metas).
-- La deuda de las tarjetas no se resta aparte: su pago es un pago fijo
-- («Cuota de la tarjeta») y restarla también la contaría dos veces.

-- 4x1000 -------------------------------------------------------------------------------

-- Cada persona puede marcar una cuenta como exenta del gravamen (GMF).
alter table public.financial_accounts
  add column gmf_exempt boolean not null default false;

create function public.set_account_gmf_exempt(p_account_id uuid, p_exempt boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
begin
  update public.financial_accounts a set gmf_exempt = coalesce(p_exempt, false)
  where a.id = account.id;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'account_gmf_set', jsonb_build_object(
    'account_id', account.id, 'exempt', coalesce(p_exempt, false)));
end;
$$;

-- 4x1000 de un pago: no aplica si sale de una tarjeta de crédito o de una
-- cuenta exenta. Sin cuenta conocida se asume que aplica (prudente).
create function public.gmf_cents(p_amount_cents bigint, p_account public.financial_accounts)
returns bigint
language sql
immutable
set search_path = ''
as $$
  select case
    when p_account.id is not null
      and (p_account.kind = 'credit_card' or p_account.gmf_exempt) then 0
    else round(p_amount_cents * 4 / 1000.0)::bigint
  end;
$$;

-- Ingresos esperados ------------------------------------------------------------------------

create table public.expected_incomes (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 60),
  amount_cents bigint not null check (amount_cents > 0),
  frequency public.obligation_frequency not null,
  anchor_date date not null,
  periods_done int not null default 0 check (periods_done >= 0),
  account_id uuid references public.financial_accounts on delete set null,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  archived_at timestamptz
);

create table public.income_receipts (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  income_id uuid not null references public.expected_incomes on delete cascade,
  due_date date not null,
  transaction_id uuid references public.transactions on delete set null,
  amount_cents bigint not null check (amount_cents > 0),
  received_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  unique (income_id, due_date)
);

create unique index income_receipts_transaction
  on public.income_receipts (transaction_id) where transaction_id is not null;

alter table public.expected_incomes enable row level security;
alter table public.income_receipts enable row level security;

create policy "expected_incomes: miembros"
  on public.expected_incomes for select to authenticated
  using (public.is_household_member(household_id));
create policy "income_receipts: miembros"
  on public.income_receipts for select to authenticated
  using (public.is_household_member(household_id));

revoke insert, update, delete on public.expected_incomes, public.income_receipts
  from anon, authenticated;
revoke all on public.expected_incomes, public.income_receipts from anon;

-- Errores nuevos: income_not_found, not_receivable.

create function public.save_expected_income(
  p_id uuid,
  p_name text,
  p_amount_cents bigint,
  p_frequency public.obligation_frequency,
  p_first_date date,
  p_account_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  account public.financial_accounts;
  current public.expected_incomes;
  iid uuid;
begin
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  if p_frequency is null or p_first_date is null then
    raise exception 'invalid_date';
  end if;
  if p_account_id is not null then
    account := public.household_account(p_account_id);
  end if;

  if p_id is null then
    insert into public.expected_incomes
      (household_id, name, amount_cents, frequency, anchor_date, account_id, created_by)
    values (hid, trim(p_name), p_amount_cents, p_frequency, p_first_date,
      p_account_id, uid)
    returning id into iid;
  else
    select * into current from public.expected_incomes i
    where i.id = p_id and i.household_id = hid and i.archived_at is null
    for update;
    if current.id is null then
      raise exception 'income_not_found';
    end if;
    update public.expected_incomes i set
      name = trim(p_name), amount_cents = p_amount_cents, frequency = p_frequency,
      anchor_date = p_first_date, account_id = p_account_id,
      periods_done = case
        when current.anchor_date = p_first_date and current.frequency = p_frequency
          then current.periods_done else 0 end
    where i.id = p_id;
    iid := p_id;
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, case when p_id is null then 'income_created' else 'income_updated' end,
    jsonb_build_object('income_id', iid, 'amount_cents', p_amount_cents));
  return iid;
end;
$$;

create function public.archive_expected_income(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  update public.expected_incomes i set archived_at = now()
  where i.id = p_id and i.household_id = hid and i.archived_at is null;
  if not found then
    raise exception 'income_not_found';
  end if;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'income_archived', jsonb_build_object('income_id', p_id));
end;
$$;

-- Ingresos esperados activos con su próxima fecha y, si hay, el movimiento
-- que parece ser ese ingreso (entra dinero, de la misma cuenta si la tiene,
-- ±10 días y ±10 % del valor, sin estar ya asignado). El hogar confirma.
create function public.household_expected_incomes()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  active as (
    select i.*, public.obligation_due(i.anchor_date, i.frequency, i.periods_done) as next_date
    from public.expected_incomes i, hid
    where i.household_id = hid.id and i.archived_at is null
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', a.id, 'name', a.name, 'amount_cents', a.amount_cents,
    'frequency', a.frequency, 'first_date', a.anchor_date,
    'next_date', a.next_date, 'account_id', a.account_id,
    'last_received_on', (
      select max(r.due_date) from public.income_receipts r where r.income_id = a.id
    ),
    'suggestion', (
      select jsonb_build_object('transaction_id', t.id,
        'description', t.description_original, 'amount_cents', t.amount_cents,
        'occurred_on', t.occurred_on)
      from public.transactions t
      where t.household_id = a.household_id and t.status = 'posted'
        and t.direction = 'in' and t.type in ('income', 'transfer')
        and (a.account_id is null or t.account_id = a.account_id)
        and t.occurred_on between a.next_date - 10 and a.next_date + 10
        and t.amount_cents between a.amount_cents * 0.9 and a.amount_cents * 1.1
        and not exists (
          select 1 from public.income_receipts r where r.transaction_id = t.id
        )
      order by abs(t.amount_cents - a.amount_cents), abs(t.occurred_on - a.next_date)
      limit 1
    )
  ) order by a.next_date, a.name), '[]'::jsonb)
  from active a;
$$;

-- Marca recibido el ingreso de la fecha actual (con su movimiento o por
-- confirmación) y pasa a la siguiente. Un ingreso único se archiva.
create function public.receive_expected_income(p_id uuid, p_transaction_id uuid default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  income public.expected_incomes;
  tx public.transactions;
  due date;
begin
  select * into income from public.expected_incomes i
  where i.id = p_id and i.household_id = hid and i.archived_at is null
  for update;
  if income.id is null then
    raise exception 'income_not_found';
  end if;
  due := public.obligation_due(income.anchor_date, income.frequency, income.periods_done);

  if p_transaction_id is not null then
    select * into tx from public.transactions t
    where t.id = p_transaction_id and t.household_id = hid;
    if tx.id is null then
      raise exception 'transaction_not_found';
    end if;
    if tx.status <> 'posted' or tx.direction <> 'in'
      or tx.type not in ('income', 'transfer')
      or exists (select 1 from public.income_receipts r where r.transaction_id = tx.id) then
      raise exception 'not_receivable';
    end if;
  end if;

  insert into public.income_receipts
    (household_id, income_id, due_date, transaction_id, amount_cents, received_by)
  values (hid, income.id, due, tx.id, coalesce(tx.amount_cents, income.amount_cents), uid);

  update public.expected_incomes i set
    periods_done = i.periods_done + 1,
    archived_at = case when i.frequency = 'once' then now() end
  where i.id = income.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'income_received', jsonb_build_object(
    'income_id', income.id, 'due_date', due, 'transaction_id', tx.id));
end;
$$;

-- Dinero disponible -----------------------------------------------------------------------

-- Saldo, comprometido hasta el próximo ingreso, reservado en metas y
-- disponible, con el detalle de cada pago fijo que se cuenta. Un pago
-- vencido y sin pagar también cuenta.
create function public.available_money()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  hid uuid := public.current_household_id();
  today date := public.bogota_today();
  snap jsonb := public.financial_snapshot();
  balance bigint := coalesce((snap ->> 'available_cents')::bigint, 0);
  next_income record;
  horizon date;
  items jsonb := '[]'::jsonb;
  committed bigint := 0;
  reserved bigint;
  ob record;
  account public.financial_accounts;
  due date;
  n int;
  gmf bigint;
begin
  select i.name, public.obligation_due(i.anchor_date, i.frequency, i.periods_done) as date,
    i.amount_cents
  into next_income
  from public.expected_incomes i
  where i.household_id = hid and i.archived_at is null
  order by 2, i.name
  limit 1;

  -- Hasta el día anterior al próximo ingreso; si ya pasó o no hay, 30 días.
  horizon := case
    when next_income.date is not null and next_income.date > today then next_income.date - 1
    else today + 30
  end;

  for ob in
    select o.* from public.obligations o
    where o.household_id = hid and o.archived_at is null
    order by o.anchor_due
  loop
    account := null;
    if ob.account_id is not null then
      select * into account from public.financial_accounts a where a.id = ob.account_id;
    end if;
    n := ob.periods_done;
    loop
      due := public.obligation_due(ob.anchor_due, ob.frequency, n);
      exit when due > horizon or n - ob.periods_done >= 60;
      gmf := public.gmf_cents(ob.amount_cents, account);
      committed := committed + ob.amount_cents + gmf;
      items := items || jsonb_build_object('obligation_id', ob.id, 'name', ob.name,
        'due_date', due, 'amount_cents', ob.amount_cents, 'gmf_cents', gmf);
      exit when ob.frequency = 'once';
      n := n + 1;
    end loop;
  end loop;

  select coalesce(sum(c.amount_cents), 0) into reserved
  from public.goal_contributions c
  join public.financial_goals g on g.id = c.goal_id
  where g.household_id = hid and g.archived_at is null;

  return jsonb_build_object(
    'today', today,
    'horizon_end', horizon,
    'next_income', case when next_income.date is null then null
      else jsonb_build_object('name', next_income.name, 'date', next_income.date,
        'amount_cents', next_income.amount_cents) end,
    'balance_cents', balance,
    'committed_cents', committed,
    'committed_items', (
      select coalesce(jsonb_agg(x order by x ->> 'due_date'), '[]'::jsonb)
      from jsonb_array_elements(items) x
    ),
    'reserved_cents', reserved,
    'available_cents', balance - committed - reserved
  );
end;
$$;

-- El resumen devuelve también si cada cuenta está exenta del 4x1000. Igual
-- que en 20261108000000_bank_emails, con gmf_exempt en cada cuenta.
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
      a.credit_limit_cents, a.match_digits, a.gmf_exempt,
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
        'gmf_exempt', gmf_exempt,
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

revoke execute on function public.gmf_cents(bigint, public.financial_accounts)
  from public, anon, authenticated;
revoke execute on function public.set_account_gmf_exempt(uuid, boolean) from public, anon;
revoke execute on function public.save_expected_income(
  uuid, text, bigint, public.obligation_frequency, date, uuid) from public, anon;
revoke execute on function public.archive_expected_income(uuid) from public, anon;
revoke execute on function public.household_expected_incomes() from public, anon;
revoke execute on function public.receive_expected_income(uuid, uuid) from public, anon;
revoke execute on function public.available_money() from public, anon;
grant execute on function public.set_account_gmf_exempt(uuid, boolean) to authenticated;
grant execute on function public.save_expected_income(
  uuid, text, bigint, public.obligation_frequency, date, uuid) to authenticated;
grant execute on function public.archive_expected_income(uuid) to authenticated;
grant execute on function public.household_expected_incomes() to authenticated;
grant execute on function public.receive_expected_income(uuid, uuid) to authenticated;
grant execute on function public.available_money() to authenticated;
