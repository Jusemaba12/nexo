-- NEXO, fase 4: presupuestos mensuales por categoría y obligaciones
-- (especificación §6.4 y §6.5).
--
-- Presupuestos: cada cambio es una versión nueva (budget_lines) que vale
-- desde el mes en que se hizo; nada se sobrescribe, así se puede comparar
-- cualquier mes con el límite que tenía. Lo gastado sale de los movimientos
-- (gastos menos devoluciones, con la categoría del hogar si la puso).
--
-- Obligaciones: pagos que se repiten (arriendo, servicios, cuotas…). Una
-- obligación solo queda pagada con un movimiento conciliado o con la
-- confirmación de un miembro (obligation_payments). Los vencimientos se
-- calculan desde la primera fecha para que «el 31» no se corra a 28 tras
-- febrero.

-- Presupuestos -------------------------------------------------------------------------

create table public.budget_lines (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  category text not null check (public.category_kind(category) = 'expense'),
  -- Cero quita el presupuesto de esa categoría desde valid_from.
  limit_cents bigint not null check (limit_cents >= 0),
  valid_from date not null check (extract(day from valid_from) = 1),
  -- Orden de los cambios: dos versiones del mismo mes, gana la última.
  seq bigint generated always as identity,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp()
);

create index budget_lines_lookup
  on public.budget_lines (household_id, category, valid_from desc, seq desc);

-- Obligaciones -------------------------------------------------------------------------

create type public.obligation_frequency as enum (
  'once', 'weekly', 'biweekly', 'monthly', 'quarterly', 'yearly'
);

create table public.obligations (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 60),
  amount_cents bigint not null check (amount_cents > 0),
  category text not null default 'other_expense'
    check (public.category_kind(category) = 'expense'),
  frequency public.obligation_frequency not null,
  -- Primer vencimiento y cuántos períodos ya se cerraron (pagados).
  anchor_due date not null,
  periods_done int not null default 0 check (periods_done >= 0),
  account_id uuid references public.financial_accounts on delete set null,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  archived_at timestamptz
);

create table public.obligation_payments (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  obligation_id uuid not null references public.obligations on delete cascade,
  due_date date not null,
  transaction_id uuid references public.transactions on delete set null,
  amount_cents bigint not null check (amount_cents > 0),
  paid_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  unique (obligation_id, due_date)
);

-- Un movimiento paga una sola obligación.
create unique index obligation_payments_transaction
  on public.obligation_payments (transaction_id) where transaction_id is not null;

alter table public.budget_lines enable row level security;
alter table public.obligations enable row level security;
alter table public.obligation_payments enable row level security;

create policy "budget_lines: miembros"
  on public.budget_lines for select to authenticated
  using (public.is_household_member(household_id));
create policy "obligations: miembros"
  on public.obligations for select to authenticated
  using (public.is_household_member(household_id));
create policy "obligation_payments: miembros"
  on public.obligation_payments for select to authenticated
  using (public.is_household_member(household_id));

revoke insert, update, delete on public.budget_lines, public.obligations,
  public.obligation_payments from anon, authenticated;
revoke all on public.budget_lines, public.obligations, public.obligation_payments
  from anon;

-- Ayudantes ----------------------------------------------------------------------------

-- Vencimiento número n (0 = el primero) de una obligación.
create function public.obligation_due(
  p_anchor date,
  p_frequency public.obligation_frequency,
  p_n int
)
returns date
language sql
immutable
set search_path = ''
as $$
  select (p_anchor + case p_frequency
    when 'once' then interval '0 days'
    when 'weekly' then p_n * interval '7 days'
    when 'biweekly' then p_n * interval '14 days'
    when 'monthly' then p_n * interval '1 month'
    when 'quarterly' then p_n * interval '3 months'
    when 'yearly' then p_n * interval '1 year'
  end)::date;
$$;

-- Gasto del hogar por categoría entre dos fechas (gastos menos devoluciones,
-- con la categoría del hogar si la puso).
create function public.category_spend(
  p_household_id uuid,
  p_from date,
  p_to date
)
returns table (category text, cents bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(a.category, t.category, 'other_expense'),
    sum(case t.type when 'refund' then -t.amount_cents else t.amount_cents end)::bigint
  from public.transactions t
  left join public.transaction_annotations a on a.transaction_id = t.id
  where t.household_id = p_household_id and t.status = 'posted'
    and t.type in ('expense', 'refund')
    and t.occurred_on >= p_from and t.occurred_on < p_to
  group by 1;
$$;

-- Funciones de presupuestos -----------------------------------------------------------------
-- Errores nuevos: invalid_category (ya existía), invalid_amount (ya
-- existía), obligation_not_found, not_payable.

-- Límite mensual de una categoría desde este mes; cero lo quita.
create function public.set_budget(p_category text, p_limit_cents bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  if public.category_kind(p_category) is distinct from 'expense' then
    raise exception 'invalid_category';
  end if;
  if p_limit_cents is null or p_limit_cents < 0 then
    raise exception 'invalid_amount';
  end if;
  insert into public.budget_lines (household_id, category, limit_cents, valid_from, created_by)
  values (hid, p_category, p_limit_cents,
    date_trunc('month', public.bogota_today())::date, uid);
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'budget_set', jsonb_build_object(
    'category', p_category, 'limit_cents', p_limit_cents));
end;
$$;

-- Presupuestos de un mes (por defecto el actual): límite vigente, gastado,
-- gastado el mes anterior y lo gastado en categorías sin presupuesto.
create function public.budget_overview(p_month date default null)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  m as (
    select date_trunc('month', coalesce(p_month, public.bogota_today()))::date as start
  ),
  limits as (
    select distinct on (b.category) b.category, b.limit_cents
    from public.budget_lines b, hid, m
    where b.household_id = hid.id and b.valid_from <= m.start
    order by b.category, b.valid_from desc, b.seq desc
  ),
  spent as (
    select s.category, s.cents from hid, m,
      public.category_spend(hid.id, m.start, (m.start + interval '1 month')::date) s
  ),
  previous as (
    select s.category, s.cents from hid, m,
      public.category_spend(hid.id, (m.start - interval '1 month')::date, m.start) s
  )
  select jsonb_build_object(
    'month', (select start from m),
    'lines', coalesce((
      select jsonb_agg(jsonb_build_object(
        'category', l.category,
        'limit_cents', l.limit_cents,
        'spent_cents', greatest(coalesce(s.cents, 0), 0),
        'previous_spent_cents', greatest(coalesce(p.cents, 0), 0)
      ) order by coalesce(s.cents, 0)::numeric / l.limit_cents desc, l.category)
      from limits l
      left join spent s on s.category = l.category
      left join previous p on p.category = l.category
      where l.limit_cents > 0
    ), '[]'::jsonb),
    'unbudgeted_spent_cents', coalesce((
      select sum(greatest(s.cents, 0)) from spent s
      where not exists (
        select 1 from limits l where l.category = s.category and l.limit_cents > 0
      )
    ), 0)
  );
$$;

-- Funciones de obligaciones -------------------------------------------------------------------

create function public.save_obligation(
  p_id uuid,
  p_name text,
  p_amount_cents bigint,
  p_category text,
  p_frequency public.obligation_frequency,
  p_first_due date,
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
  current public.obligations;
  oid uuid;
begin
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  if public.category_kind(p_category) is distinct from 'expense' then
    raise exception 'invalid_category';
  end if;
  if p_frequency is null or p_first_due is null then
    raise exception 'invalid_date';
  end if;
  if p_account_id is not null then
    account := public.household_account(p_account_id);
  end if;

  if p_id is null then
    insert into public.obligations (household_id, name, amount_cents, category,
      frequency, anchor_due, account_id, created_by)
    values (hid, trim(p_name), p_amount_cents, p_category, p_frequency,
      p_first_due, p_account_id, uid)
    returning id into oid;
  else
    select * into current from public.obligations o
    where o.id = p_id and o.household_id = hid and o.archived_at is null
    for update;
    if current.id is null then
      raise exception 'obligation_not_found';
    end if;
    -- Cambiar la fecha o la frecuencia vuelve a contar desde la fecha nueva.
    update public.obligations o set
      name = trim(p_name), amount_cents = p_amount_cents, category = p_category,
      frequency = p_frequency, anchor_due = p_first_due, account_id = p_account_id,
      periods_done = case
        when current.anchor_due = p_first_due and current.frequency = p_frequency
          then current.periods_done else 0 end
    where o.id = p_id;
    oid := p_id;
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, case when p_id is null then 'obligation_created'
    else 'obligation_updated' end, jsonb_build_object(
    'obligation_id', oid, 'amount_cents', p_amount_cents, 'frequency', p_frequency));
  return oid;
end;
$$;

create function public.archive_obligation(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  update public.obligations o set archived_at = now()
  where o.id = p_id and o.household_id = hid and o.archived_at is null;
  if not found then
    raise exception 'obligation_not_found';
  end if;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'obligation_archived', jsonb_build_object('obligation_id', p_id));
end;
$$;

-- Obligaciones activas con su próximo vencimiento y, si hay, el movimiento
-- que parece ser su pago: un gasto o transferencia que sale, de la misma
-- cuenta si la obligación la tiene, entre 10 días antes y 10 después del
-- vencimiento, por un valor entre 90 % y 110 % y que no pague ya otra
-- obligación. NEXO solo lo sugiere: el hogar confirma.
create function public.household_obligations()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  active as (
    select o.*, public.obligation_due(o.anchor_due, o.frequency, o.periods_done) as next_due
    from public.obligations o, hid
    where o.household_id = hid.id and o.archived_at is null
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', a.id, 'name', a.name, 'amount_cents', a.amount_cents,
    'category', a.category, 'frequency', a.frequency, 'first_due', a.anchor_due,
    'next_due', a.next_due, 'account_id', a.account_id,
    'last_paid_on', (
      select max(p.due_date) from public.obligation_payments p
      where p.obligation_id = a.id
    ),
    'suggestion', (
      select jsonb_build_object('transaction_id', t.id,
        'description', t.description_original, 'amount_cents', t.amount_cents,
        'occurred_on', t.occurred_on)
      from public.transactions t
      where t.household_id = a.household_id and t.status = 'posted'
        and t.direction = 'out' and t.type in ('expense', 'transfer')
        and (a.account_id is null or t.account_id = a.account_id)
        and t.occurred_on between a.next_due - 10 and a.next_due + 10
        and t.amount_cents between a.amount_cents * 0.9 and a.amount_cents * 1.1
        and not exists (
          select 1 from public.obligation_payments p where p.transaction_id = t.id
        )
      order by abs(t.amount_cents - a.amount_cents), abs(t.occurred_on - a.next_due)
      limit 1
    )
  ) order by a.next_due, a.name), '[]'::jsonb)
  from active a;
$$;

-- Marca pagado el vencimiento actual, con el movimiento que lo pagó o con
-- la confirmación de quien llama, y pasa al siguiente. Una obligación única
-- se archiva al pagarla.
create function public.pay_obligation(p_id uuid, p_transaction_id uuid default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  ob public.obligations;
  tx public.transactions;
  due date;
begin
  select * into ob from public.obligations o
  where o.id = p_id and o.household_id = hid and o.archived_at is null
  for update;
  if ob.id is null then
    raise exception 'obligation_not_found';
  end if;
  due := public.obligation_due(ob.anchor_due, ob.frequency, ob.periods_done);

  if p_transaction_id is not null then
    select * into tx from public.transactions t
    where t.id = p_transaction_id and t.household_id = hid;
    if tx.id is null then
      raise exception 'transaction_not_found';
    end if;
    if tx.status <> 'posted' or tx.direction <> 'out'
      or tx.type not in ('expense', 'transfer')
      or exists (
        select 1 from public.obligation_payments p where p.transaction_id = tx.id
      ) then
      raise exception 'not_payable';
    end if;
  end if;

  insert into public.obligation_payments
    (household_id, obligation_id, due_date, transaction_id, amount_cents, paid_by)
  values (hid, ob.id, due, tx.id, coalesce(tx.amount_cents, ob.amount_cents), uid);

  update public.obligations o set
    periods_done = o.periods_done + 1,
    archived_at = case when o.frequency = 'once' then now() end
  where o.id = ob.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'obligation_paid', jsonb_build_object(
    'obligation_id', ob.id, 'due_date', due, 'transaction_id', tx.id));
end;
$$;

-- Permisos ----------------------------------------------------------------------------

revoke execute on function public.category_spend(uuid, date, date) from public, anon, authenticated;
revoke execute on function public.set_budget(text, bigint) from public, anon;
revoke execute on function public.budget_overview(date) from public, anon;
revoke execute on function public.save_obligation(
  uuid, text, bigint, text, public.obligation_frequency, date, uuid) from public, anon;
revoke execute on function public.archive_obligation(uuid) from public, anon;
revoke execute on function public.household_obligations() from public, anon;
revoke execute on function public.pay_obligation(uuid, uuid) from public, anon;
grant execute on function public.set_budget(text, bigint) to authenticated;
grant execute on function public.budget_overview(date) to authenticated;
grant execute on function public.save_obligation(
  uuid, text, bigint, text, public.obligation_frequency, date, uuid) to authenticated;
grant execute on function public.archive_obligation(uuid) to authenticated;
grant execute on function public.household_obligations() to authenticated;
grant execute on function public.pay_obligation(uuid, uuid) to authenticated;
