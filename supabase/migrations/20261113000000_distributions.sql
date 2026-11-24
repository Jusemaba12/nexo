-- NEXO, fase 5, paso 2: reparto de los ingresos con aprobación
-- (especificación §6.6, ADR-007: basta un miembro).
--
-- NEXO prepara una propuesta por ingreso confirmado (una por movimiento) y
-- el hogar la edita y la aprueba. Partidas:
--   obligations  pagos fijos hasta el próximo ingreso (informativa: ya
--                están en lo comprometido del disponible)
--   variable     lo que queda de los presupuestos del mes (informativa)
--   goal         aporte a una meta (al aprobar se registra el aporte)
--   personal     monto libre de cada miembro (al aprobar queda reservado)
--   flexible     el resto
-- La suma no puede pasar del ingreso, y lo que se reserva (metas y montos
-- libres) no puede pasar del disponible. Las reservas son virtuales: no se
-- mueve plata entre cuentas.

create type public.distribution_status as enum ('proposed', 'approved', 'rejected');
create type public.distribution_kind as enum (
  'obligations', 'variable', 'goal', 'personal', 'flexible'
);

create table public.distributions (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  transaction_id uuid not null unique references public.transactions on delete cascade,
  income_cents bigint not null check (income_cents > 0),
  status public.distribution_status not null default 'proposed',
  created_at timestamptz not null default clock_timestamp(),
  decided_by uuid references auth.users on delete set null,
  decided_at timestamptz
);

create table public.distribution_lines (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  distribution_id uuid not null references public.distributions on delete cascade,
  position int not null,
  kind public.distribution_kind not null,
  amount_cents bigint not null check (amount_cents >= 0),
  goal_id uuid references public.financial_goals on delete set null,
  member_id uuid references auth.users on delete set null,
  -- De dónde sale la cifra, para explicarla: el total de pagos fijos, lo
  -- que queda de los presupuestos o el aporte mensual de la meta, y la
  -- fecha hasta la que se cuenta.
  basis_cents bigint,
  basis_date date
);

create index distribution_lines_distribution
  on public.distribution_lines (distribution_id, position);

create table public.reservations (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  distribution_line_id uuid references public.distribution_lines on delete set null,
  member_id uuid references auth.users on delete set null,
  amount_cents bigint not null check (amount_cents > 0),
  created_at timestamptz not null default clock_timestamp(),
  released_at timestamptz,
  released_by uuid references auth.users on delete set null
);

alter table public.distributions enable row level security;
alter table public.distribution_lines enable row level security;
alter table public.reservations enable row level security;

create policy "distributions: miembros"
  on public.distributions for select to authenticated
  using (public.is_household_member(household_id));
create policy "distribution_lines: miembros"
  on public.distribution_lines for select to authenticated
  using (public.is_household_member(household_id));
create policy "reservations: miembros"
  on public.reservations for select to authenticated
  using (public.is_household_member(household_id));

revoke insert, update, delete on public.distributions, public.distribution_lines,
  public.reservations from anon, authenticated;
revoke all on public.distributions, public.distribution_lines, public.reservations
  from anon;

-- Errores nuevos: not_distributable, distribution_not_found, not_pending
-- (ya existía), over_income, over_available, reservation_not_found.

-- Prepara (o devuelve, si ya existe) la propuesta para un ingreso.
create function public.prepare_distribution(p_transaction_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
  did uuid;
  m jsonb := public.available_money();
  income bigint;
  remaining bigint;
  reservable bigint;
  committed bigint := (m ->> 'committed_cents')::bigint;
  horizon date := (m ->> 'horizon_end')::date;
  budget_left bigint;
  amount bigint;
  pos int := 0;
  g record;
  member record;
  members int;
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.status <> 'posted' or tx.type <> 'income' then
    raise exception 'not_distributable';
  end if;
  select d.id into did from public.distributions d where d.transaction_id = tx.id;
  if did is not null then
    return did;
  end if;

  income := tx.amount_cents;
  remaining := income;
  -- El ingreso ya está en el saldo, así que ya cuenta en el disponible.
  reservable := greatest((m ->> 'available_cents')::bigint, 0);

  insert into public.distributions (household_id, transaction_id, income_cents)
  values (hid, tx.id, income)
  returning id into did;

  -- 1. Pagos fijos hasta el próximo ingreso.
  amount := least(remaining, committed);
  if amount > 0 then
    pos := pos + 1;
    insert into public.distribution_lines (household_id, distribution_id, position,
      kind, amount_cents, basis_cents, basis_date)
    values (hid, did, pos, 'obligations', amount, committed, horizon);
    remaining := remaining - amount;
  end if;

  -- 2. Lo que queda de los presupuestos del mes.
  select coalesce(sum(greatest((l ->> 'limit_cents')::bigint
    - (l ->> 'spent_cents')::bigint, 0)), 0)
  into budget_left
  from jsonb_array_elements(public.budget_overview() -> 'lines') l;
  amount := least(remaining, budget_left);
  if amount > 0 then
    pos := pos + 1;
    insert into public.distribution_lines (household_id, distribution_id, position,
      kind, amount_cents, basis_cents)
    values (hid, did, pos, 'variable', amount, budget_left);
    remaining := remaining - amount;
  end if;

  -- 3. Metas pendientes: el fondo de emergencias primero, luego por fecha.
  -- Con fecha, su aporte mensual; el fondo de emergencias sin fecha, el
  -- 10 % del ingreso. Nunca más de lo que le falta a la meta.
  for g in
    select x ->> 'id' as id, x ->> 'kind' as kind,
      (x ->> 'monthly_needed_cents')::bigint as monthly,
      (x ->> 'target_cents')::bigint - (x ->> 'saved_cents')::bigint as missing
    from jsonb_array_elements(public.household_goals()) x
    where x ->> 'achieved_at' is null
    order by (x ->> 'kind') <> 'emergency', x ->> 'target_date' nulls last
  loop
    amount := least(remaining, reservable, g.missing, coalesce(g.monthly,
      case when g.kind = 'emergency' then round(income * 0.10)::bigint else 0 end));
    if amount > 0 then
      pos := pos + 1;
      insert into public.distribution_lines (household_id, distribution_id, position,
        kind, amount_cents, goal_id, basis_cents)
      values (hid, did, pos, 'goal', amount, g.id::uuid, g.monthly);
      remaining := remaining - amount;
      reservable := reservable - amount;
    end if;
  end loop;

  -- 4. Un monto libre para cada miembro: el 5 % del ingreso.
  select count(*) into members from public.household_members hm
  where hm.household_id = hid and hm.status = 'active';
  for member in
    select hm.user_id from public.household_members hm
    where hm.household_id = hid and hm.status = 'active'
    order by hm.joined_at
  loop
    amount := least(remaining, reservable, round(income * 0.05)::bigint);
    if amount > 0 then
      pos := pos + 1;
      insert into public.distribution_lines (household_id, distribution_id, position,
        kind, amount_cents, member_id)
      values (hid, did, pos, 'personal', amount, member.user_id);
      remaining := remaining - amount;
      reservable := reservable - amount;
    end if;
  end loop;

  -- 5. El resto, flexible.
  if remaining > 0 then
    pos := pos + 1;
    insert into public.distribution_lines (household_id, distribution_id, position,
      kind, amount_cents)
    values (hid, did, pos, 'flexible', remaining);
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'distribution_prepared', jsonb_build_object(
    'distribution_id', did, 'transaction_id', tx.id, 'income_cents', income));
  return did;
end;
$$;

-- Aprueba la propuesta con los valores que dejó el hogar (p_amounts:
-- [{"line_id": …, "amount_cents": …}]; las partidas que no vienen quedan
-- igual). Registra los aportes a metas y reserva los montos libres.
create function public.approve_distribution(p_id uuid, p_amounts jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  d public.distributions;
  item jsonb;
  line public.distribution_lines;
  total bigint;
  reserving bigint;
  available bigint;
begin
  select * into d from public.distributions x
  where x.id = p_id and x.household_id = hid
  for update;
  if d.id is null then
    raise exception 'distribution_not_found';
  end if;
  if d.status <> 'proposed' then
    raise exception 'not_pending';
  end if;

  for item in select * from jsonb_array_elements(coalesce(p_amounts, '[]'::jsonb)) loop
    if jsonb_typeof(item -> 'amount_cents') is distinct from 'number'
      or (item ->> 'amount_cents') !~ '^[0-9]{1,16}$' then
      raise exception 'invalid_amount';
    end if;
    update public.distribution_lines l set amount_cents = (item ->> 'amount_cents')::bigint
    where l.id = (item ->> 'line_id')::uuid and l.distribution_id = d.id;
  end loop;

  select coalesce(sum(l.amount_cents), 0),
    coalesce(sum(l.amount_cents) filter (where l.kind in ('goal', 'personal')), 0)
  into total, reserving
  from public.distribution_lines l where l.distribution_id = d.id;
  if total > d.income_cents then
    raise exception 'over_income';
  end if;
  available := greatest((public.available_money() ->> 'available_cents')::bigint, 0);
  if reserving > available then
    raise exception 'over_available';
  end if;

  for line in
    select * from public.distribution_lines l
    where l.distribution_id = d.id and l.amount_cents > 0
      and l.kind in ('goal', 'personal')
    order by l.position
  loop
    if line.kind = 'goal' and line.goal_id is not null then
      perform public.add_goal_contribution(line.goal_id, line.amount_cents, 'Reparto');
    elsif line.kind = 'personal' then
      insert into public.reservations
        (household_id, distribution_line_id, member_id, amount_cents)
      values (hid, line.id, line.member_id, line.amount_cents);
    end if;
  end loop;

  update public.distributions x set status = 'approved', decided_by = uid,
    decided_at = now()
  where x.id = d.id;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'distribution_approved', jsonb_build_object(
    'distribution_id', d.id, 'total_cents', total, 'reserved_cents', reserving));
end;
$$;

create function public.reject_distribution(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  update public.distributions x set status = 'rejected', decided_by = uid,
    decided_at = now()
  where x.id = p_id and x.household_id = hid and x.status = 'proposed';
  if not found then
    raise exception 'not_pending';
  end if;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'distribution_rejected', jsonb_build_object('distribution_id', p_id));
end;
$$;

-- Propuestas pendientes y las últimas decididas, con sus partidas.
create function public.household_distributions()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  shown as (
    (select d.* from public.distributions d, hid
     where d.household_id = hid.id and d.status = 'proposed')
    union all
    (select d.* from public.distributions d, hid
     where d.household_id = hid.id and d.status <> 'proposed'
     order by d.decided_at desc limit 5)
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', d.id, 'transaction_id', d.transaction_id, 'income_cents', d.income_cents,
    'status', d.status, 'created_at', d.created_at, 'decided_at', d.decided_at,
    'decided_by_name', (select p.display_name from public.profiles p
      where p.user_id = d.decided_by),
    'description', (select t.description_original from public.transactions t
      where t.id = d.transaction_id),
    'occurred_on', (select t.occurred_on from public.transactions t
      where t.id = d.transaction_id),
    'lines', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', l.id, 'kind', l.kind, 'amount_cents', l.amount_cents,
        'goal_id', l.goal_id,
        'goal_name', (select g.name from public.financial_goals g where g.id = l.goal_id),
        'member_id', l.member_id,
        'member_name', (select p.display_name from public.profiles p
          where p.user_id = l.member_id),
        'basis_cents', l.basis_cents, 'basis_date', l.basis_date
      ) order by l.position), '[]'::jsonb)
      from public.distribution_lines l where l.distribution_id = d.id
    )
  ) order by d.status <> 'proposed', d.created_at desc), '[]'::jsonb)
  from shown d;
$$;

-- Montos libres reservados y sin usar.
create function public.household_reservations()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', r.id, 'amount_cents', r.amount_cents, 'member_id', r.member_id,
    'member_name', (select p.display_name from public.profiles p
      where p.user_id = r.member_id),
    'created_at', r.created_at
  ) order by r.created_at desc), '[]'::jsonb)
  from public.reservations r
  where r.household_id = public.current_household_id() and r.released_at is null;
$$;

-- «Ya lo usé»: libera un monto reservado.
create function public.release_reservation(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  update public.reservations r set released_at = now(), released_by = uid
  where r.id = p_id and r.household_id = hid and r.released_at is null;
  if not found then
    raise exception 'reservation_not_found';
  end if;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'reservation_released', jsonb_build_object('reservation_id', p_id));
end;
$$;

-- Lo reservado del disponible suma ahora los montos libres sin usar.
-- Igual que en 20261112000000_available_money salvo «reserved».
create or replace function public.available_money()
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
  goals_reserved bigint;
  personal_reserved bigint;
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

  select coalesce(sum(c.amount_cents), 0) into goals_reserved
  from public.goal_contributions c
  join public.financial_goals g on g.id = c.goal_id
  where g.household_id = hid and g.archived_at is null;
  select coalesce(sum(r.amount_cents), 0) into personal_reserved
  from public.reservations r
  where r.household_id = hid and r.released_at is null;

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
    'reserved_cents', goals_reserved + personal_reserved,
    'goals_reserved_cents', goals_reserved,
    'personal_reserved_cents', personal_reserved,
    'available_cents', balance - committed - goals_reserved - personal_reserved
  );
end;
$$;

-- Confirmar un ingreso esperado con su movimiento prepara también la
-- propuesta de reparto. Igual que en 20261112000000_available_money salvo
-- la última llamada.
create or replace function public.receive_expected_income(p_id uuid, p_transaction_id uuid default null)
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

  if tx.id is not null and tx.type = 'income' then
    perform public.prepare_distribution(tx.id);
  end if;
end;
$$;

revoke execute on function public.prepare_distribution(uuid) from public, anon;
revoke execute on function public.approve_distribution(uuid, jsonb) from public, anon;
revoke execute on function public.reject_distribution(uuid) from public, anon;
revoke execute on function public.household_distributions() from public, anon;
revoke execute on function public.household_reservations() from public, anon;
revoke execute on function public.release_reservation(uuid) from public, anon;
grant execute on function public.prepare_distribution(uuid) to authenticated;
grant execute on function public.approve_distribution(uuid, jsonb) to authenticated;
grant execute on function public.reject_distribution(uuid) to authenticated;
grant execute on function public.household_distributions() to authenticated;
grant execute on function public.household_reservations() to authenticated;
grant execute on function public.release_reservation(uuid) to authenticated;
