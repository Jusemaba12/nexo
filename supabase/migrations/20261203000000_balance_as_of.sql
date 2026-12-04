-- Saldo confirmado con fecha (ADR-023).
--
-- El saldo conciliado de una cuenta es su último saldo confirmado más los
-- movimientos posteriores. Hasta ahora el saldo confirmado a mano quedaba
-- siempre con la hora en que se escribía: un saldo inicial escrito hoy
-- dejaba fuera todos los movimientos de antes de hoy (se daban por
-- incluidos) aunque fueran posteriores a ese saldo.
--
-- record_balance acepta ahora la fecha a la que corresponde el saldo
-- (p_as_of). Con una fecha anterior a hoy:
-- - el saldo queda al inicio de ese día (cuentan los movimientos de ese día
--   en adelante);
-- - los saldos confirmados posteriores de esa cuenta quedan reemplazados
--   (superseded_at), sin borrarse, porque el hogar acaba de decir cuál era
--   el saldo en una fecha anterior; queda en audit_logs.
-- Sin fecha o con la de hoy, todo sigue como antes.

alter table public.balance_snapshots add column superseded_at timestamptz;

drop function public.record_balance(uuid, bigint);

-- Confirma el saldo de una cuenta: el que muestra el banco ahora o, con
-- p_as_of, el que tenía al empezar ese día. Errores: invalid_amount,
-- invalid_date, account_not_found.
create function public.record_balance(
  p_account_id uuid,
  p_balance_cents bigint,
  p_as_of date default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
  today date := public.bogota_today();
  at_time timestamptz;
  replaced int := 0;
begin
  if p_balance_cents is null then
    raise exception 'invalid_amount';
  end if;
  if p_as_of is not null and p_as_of > today then
    raise exception 'invalid_date';
  end if;

  if p_as_of is null or p_as_of = today then
    at_time := clock_timestamp();
  else
    at_time := p_as_of::timestamp at time zone 'America/Bogota';
    update public.balance_snapshots s set superseded_at = clock_timestamp()
    where s.account_id = account.id and s.superseded_at is null
      and s.recorded_at >= at_time;
    get diagnostics replaced = row_count;
  end if;

  insert into public.balance_snapshots
    (household_id, account_id, balance_cents, recorded_at, created_by)
  values (account.household_id, account.id, p_balance_cents, at_time, uid);

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'balance_recorded', jsonb_build_object(
    'account_id', account.id, 'balance_cents', p_balance_cents,
    'as_of', coalesce(p_as_of, today), 'replaced', replaced
  ));
end;
$$;

-- El resumen parte del último saldo confirmado que no fue reemplazado.
-- Igual que en 20261115000000_account_categories salvo ese filtro.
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
    where s.household_id = hid.id and s.superseded_at is null
    order by s.account_id, s.recorded_at desc
  ),
  accounts as (
    select a.id, a.name, a.institution, a.kind, a.created_at,
      a.credit_limit_cents, a.match_digits, a.gmf_exempt,
      a.account_category, a.category_label,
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
        'category', account_category, 'category_label', category_label,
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

revoke execute on function public.record_balance(uuid, bigint, date) from public, anon;
grant execute on function public.record_balance(uuid, bigint, date) to authenticated;
