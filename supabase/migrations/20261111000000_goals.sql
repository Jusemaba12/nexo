-- NEXO, fase 4: metas del hogar (especificación §5, §6.1).
--
-- Una meta tiene un valor objetivo y, si quieren, una fecha. Lo ahorrado es
-- la suma de los aportes que registra el hogar (goal_contributions); los
-- retiros son aportes negativos. Es dinero apartado de forma virtual: no se
-- mueve nada en las cuentas (las reservas y la distribución automática
-- llegan en la fase 5). El aporte mensual necesario lo calcula el servidor.

create type public.goal_kind as enum (
  'emergency', 'travel', 'housing', 'vehicle', 'purchase', 'custom'
);

create table public.financial_goals (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 60),
  kind public.goal_kind not null default 'custom',
  target_cents bigint not null check (target_cents > 0),
  target_date date,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  achieved_at timestamptz,
  archived_at timestamptz
);

create table public.goal_contributions (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households on delete cascade,
  goal_id uuid not null references public.financial_goals on delete cascade,
  -- Positivo es un aporte; negativo, un retiro.
  amount_cents bigint not null check (amount_cents <> 0),
  note text not null default '' check (char_length(note) <= 200),
  contributed_on date not null,
  seq bigint generated always as identity,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default clock_timestamp()
);

create index goal_contributions_goal on public.goal_contributions (goal_id, seq desc);

alter table public.financial_goals enable row level security;
alter table public.goal_contributions enable row level security;

create policy "financial_goals: miembros"
  on public.financial_goals for select to authenticated
  using (public.is_household_member(household_id));
create policy "goal_contributions: miembros"
  on public.goal_contributions for select to authenticated
  using (public.is_household_member(household_id));

revoke insert, update, delete on public.financial_goals, public.goal_contributions
  from anon, authenticated;
revoke all on public.financial_goals, public.goal_contributions from anon;

-- Errores nuevos: goal_not_found, insufficient_goal_balance.

create function public.save_goal(
  p_id uuid,
  p_name text,
  p_kind public.goal_kind,
  p_target_cents bigint,
  p_target_date date
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  gid uuid;
  saved bigint;
begin
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  if p_target_cents is null or p_target_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  if p_target_date is not null and p_target_date <= public.bogota_today() then
    raise exception 'invalid_date';
  end if;

  if p_id is null then
    insert into public.financial_goals
      (household_id, name, kind, target_cents, target_date, created_by)
    values (hid, trim(p_name), coalesce(p_kind, 'custom'), p_target_cents,
      p_target_date, uid)
    returning id into gid;
  else
    update public.financial_goals g set
      name = trim(p_name), kind = coalesce(p_kind, g.kind),
      target_cents = p_target_cents, target_date = p_target_date
    where g.id = p_id and g.household_id = hid and g.archived_at is null
    returning id into gid;
    if gid is null then
      raise exception 'goal_not_found';
    end if;
    -- Cambiar el objetivo puede alcanzar la meta o dejarla pendiente.
    select coalesce(sum(c.amount_cents), 0) into saved
    from public.goal_contributions c where c.goal_id = gid;
    update public.financial_goals g set achieved_at = case
      when saved >= g.target_cents then coalesce(g.achieved_at, now()) end
    where g.id = gid;
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, case when p_id is null then 'goal_created' else 'goal_updated' end,
    jsonb_build_object('goal_id', gid, 'target_cents', p_target_cents));
  return gid;
end;
$$;

create function public.archive_goal(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
begin
  update public.financial_goals g set archived_at = now()
  where g.id = p_id and g.household_id = hid and g.archived_at is null;
  if not found then
    raise exception 'goal_not_found';
  end if;
  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'goal_archived', jsonb_build_object('goal_id', p_id));
end;
$$;

-- Aporte (positivo) o retiro (negativo). No se puede retirar más de lo
-- ahorrado. Marca la meta como alcanzada al llegar al objetivo y lo quita si
-- un retiro la deja por debajo.
create function public.add_goal_contribution(
  p_goal_id uuid,
  p_amount_cents bigint,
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
  goal public.financial_goals;
  saved bigint;
begin
  select * into goal from public.financial_goals g
  where g.id = p_goal_id and g.household_id = hid and g.archived_at is null
  for update;
  if goal.id is null then
    raise exception 'goal_not_found';
  end if;
  if p_amount_cents is null or p_amount_cents = 0 then
    raise exception 'invalid_amount';
  end if;
  select coalesce(sum(c.amount_cents), 0) into saved
  from public.goal_contributions c where c.goal_id = goal.id;
  if saved + p_amount_cents < 0 then
    raise exception 'insufficient_goal_balance';
  end if;

  insert into public.goal_contributions
    (household_id, goal_id, amount_cents, note, contributed_on, created_by)
  values (hid, goal.id, p_amount_cents, left(trim(coalesce(p_note, '')), 200),
    public.bogota_today(), uid);

  update public.financial_goals g set achieved_at = case
    when saved + p_amount_cents >= g.target_cents then coalesce(g.achieved_at, now())
  end
  where g.id = goal.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, case when p_amount_cents > 0 then 'goal_contribution'
    else 'goal_withdrawal' end, jsonb_build_object(
    'goal_id', goal.id, 'amount_cents', p_amount_cents));
end;
$$;

-- Metas activas con lo ahorrado, el aporte mensual necesario para llegar a
-- la fecha (lo que falta entre los meses que quedan, al menos uno) y los
-- últimos aportes.
create function public.household_goals()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with hid as (select public.current_household_id() as id),
  today as (select public.bogota_today() as d),
  goals as (
    select g.*,
      coalesce((select sum(c.amount_cents) from public.goal_contributions c
        where c.goal_id = g.id), 0) as saved_cents
    from public.financial_goals g, hid
    where g.household_id = hid.id and g.archived_at is null
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', g.id, 'name', g.name, 'kind', g.kind,
    'target_cents', g.target_cents, 'target_date', g.target_date,
    'saved_cents', g.saved_cents, 'achieved_at', g.achieved_at,
    'months_left', case when g.target_date is null then null else greatest(1,
      (extract(year from age(g.target_date, t.d)) * 12
        + extract(month from age(g.target_date, t.d)))::int
      + case when extract(day from age(g.target_date, t.d)) > 0 then 1 else 0 end)
    end,
    'monthly_needed_cents', case
      when g.target_date is null or g.saved_cents >= g.target_cents then null
      else ceil((g.target_cents - g.saved_cents)::numeric / greatest(1,
        (extract(year from age(g.target_date, t.d)) * 12
          + extract(month from age(g.target_date, t.d)))::int
        + case when extract(day from age(g.target_date, t.d)) > 0 then 1 else 0 end))::bigint
    end,
    'contributions', coalesce((
      select jsonb_agg(jsonb_build_object('amount_cents', c.amount_cents,
        'note', c.note, 'contributed_on', c.contributed_on) order by c.seq desc)
      from (select * from public.goal_contributions c2 where c2.goal_id = g.id
        order by c2.seq desc limit 10) c
    ), '[]'::jsonb)
  ) order by g.achieved_at is not null, g.target_date nulls last, g.created_at), '[]'::jsonb)
  from goals g, today t;
$$;

revoke execute on function public.save_goal(uuid, text, public.goal_kind, bigint, date)
  from public, anon;
revoke execute on function public.archive_goal(uuid) from public, anon;
revoke execute on function public.add_goal_contribution(uuid, bigint, text) from public, anon;
revoke execute on function public.household_goals() from public, anon;
grant execute on function public.save_goal(uuid, text, public.goal_kind, bigint, date)
  to authenticated;
grant execute on function public.archive_goal(uuid) to authenticated;
grant execute on function public.add_goal_contribution(uuid, bigint, text) to authenticated;
grant execute on function public.household_goals() to authenticated;
