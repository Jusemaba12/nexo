-- NEXO: categoría de las cuentas y editar sus datos.
--
-- Cada cuenta tiene una categoría (presupuesto mensual, ahorros u otra con
-- un nombre propio) que ordena las listas de la app. La categoría no toca
-- el saldo ni los movimientos. Las cuentas que ya existen quedan en «otra».
-- Para añadir categorías basta con ampliar el check y el enum de la app.

alter table public.financial_accounts
  add column account_category text not null default 'other'
    check (account_category in ('monthly_budget', 'savings', 'other')),
  add column category_label text not null default ''
    check (char_length(category_label) <= 30);

-- Crear una cuenta con su categoría. Se cambia la firma: los parámetros
-- nuevos tienen valor por defecto, así que las llamadas de antes siguen
-- funcionando.
drop function public.create_account(text, text, public.account_kind, bigint, bigint);

create function public.create_account(
  p_name text,
  p_institution text,
  p_kind public.account_kind,
  p_balance_cents bigint,
  p_credit_limit_cents bigint default null,
  p_category text default 'other',
  p_category_label text default ''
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
  v_category text := coalesce(p_category, 'other');
  v_label text := case when coalesce(p_category, 'other') = 'other'
    then trim(coalesce(p_category_label, '')) else '' end;
begin
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60
    or char_length(trim(coalesce(p_institution, ''))) > 60 then
    raise exception 'invalid_name';
  end if;
  if v_category not in ('monthly_budget', 'savings', 'other')
    or char_length(v_label) > 30 then
    raise exception 'invalid_account_category';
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
    account_category, category_label, owner_user_id, created_by
  ) values (
    hid, trim(p_name), trim(coalesce(p_institution, '')), p_kind,
    p_credit_limit_cents, v_category, v_label, uid, uid
  )
  returning id into aid;

  insert into public.balance_snapshots
    (household_id, account_id, balance_cents, created_by)
  values (hid, aid, p_balance_cents, uid);

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'account_created', jsonb_build_object(
    'account_id', aid, 'balance_cents', p_balance_cents,
    'credit_limit_cents', p_credit_limit_cents, 'category', v_category
  ));
  return aid;
end;
$$;

-- Editar nombre, banco y categoría. El tipo no cambia (en las tarjetas el
-- saldo es la deuda en negativo) y el saldo se corrige con un saldo
-- confirmado, nunca aquí.
create function public.update_account(
  p_account_id uuid,
  p_name text,
  p_institution text,
  p_category text,
  p_category_label text default ''
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  account public.financial_accounts := public.household_account(p_account_id);
  v_category text := coalesce(p_category, 'other');
  v_label text := case when coalesce(p_category, 'other') = 'other'
    then trim(coalesce(p_category_label, '')) else '' end;
begin
  if char_length(trim(coalesce(p_name, ''))) not between 1 and 60
    or char_length(trim(coalesce(p_institution, ''))) > 60 then
    raise exception 'invalid_name';
  end if;
  if v_category not in ('monthly_budget', 'savings', 'other')
    or char_length(v_label) > 30 then
    raise exception 'invalid_account_category';
  end if;

  update public.financial_accounts a set
    name = trim(p_name),
    institution = trim(coalesce(p_institution, '')),
    account_category = v_category,
    category_label = v_label
  where a.id = account.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (account.household_id, uid, 'account_updated', jsonb_build_object(
    'account_id', account.id,
    'before', jsonb_build_object('name', account.name,
      'institution', account.institution,
      'category', account.account_category,
      'category_label', account.category_label),
    'after', jsonb_build_object('name', trim(p_name),
      'institution', trim(coalesce(p_institution, '')),
      'category', v_category, 'category_label', v_label)
  ));
end;
$$;

-- El resumen incluye la categoría de cada cuenta (el orden lo decide la
-- app con una sola regla, account_order.dart).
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

revoke execute on function public.create_account(
  text, text, public.account_kind, bigint, bigint, text, text) from public, anon;
grant execute on function public.create_account(
  text, text, public.account_kind, bigint, bigint, text, text) to authenticated;
revoke execute on function public.update_account(uuid, text, text, text, text)
  from public, anon;
grant execute on function public.update_account(uuid, text, text, text, text)
  to authenticated;
