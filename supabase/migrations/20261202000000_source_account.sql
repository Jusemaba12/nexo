-- Cuenta de origen de cada movimiento (ADR-022).
--
-- Cada movimiento ya tenía su cuenta (transactions.account_id) y el saldo de
-- cada cuenta ya salía solo de sus movimientos. Lo que faltaba:
--
-- 1. El presupuesto mensual. Si el hogar tiene alguna cuenta activa de
--    categoría «monthly_budget», los presupuestos (category_spend), el
--    disponible (available_money) y los datos de la proyección
--    (projection_inputs) cuentan solo esas cuentas. La clasificación se lee
--    al consultar: si se reclasifica una cuenta o se cambia la cuenta de un
--    movimiento, todo se recalcula solo, también hacia atrás. Sin ninguna
--    cuenta de presupuesto mensual todo sigue como antes.
-- 2. Lo reservado para metas se cubre primero con el saldo de las cuentas
--    que no son del presupuesto (Ahorros y demás); del presupuesto solo se
--    resta lo que esas cuentas no alcanzan a cubrir.
-- 3. Editar un movimiento (edit_transaction): los registrados a mano
--    cambian valor, cuenta, fecha y descripción; los que llegaron del banco
--    solo de cuenta. Queda en audit_logs con el antes y el después.
--
-- Las transferencias y los préstamos siguen fuera de gastos e ingresos.

-- ¿El hogar separa el presupuesto mensual? (tiene alguna cuenta activa de
-- esa categoría).
create function public.budget_scoped(p_household_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.financial_accounts a
    where a.household_id = p_household_id
      and a.account_category = 'monthly_budget'
      and a.archived_at is null
  );
$$;

-- ¿Lo de esta cuenta cuenta para el presupuesto mensual? Sin cuenta (un
-- pago fijo sin cuenta elegida) o sin separación, sí.
create function public.in_budget(p_household_id uuid, p_account_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_account_id is null
    or not public.budget_scoped(p_household_id)
    or exists (
      select 1 from public.financial_accounts a
      where a.id = p_account_id
        and a.household_id = p_household_id
        and a.account_category = 'monthly_budget'
    );
$$;

-- Gasto por categoría del presupuesto mensual. Igual que en
-- 20261110000000_budgets_obligations salvo el filtro de la cuenta.
create or replace function public.category_spend(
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
  join public.financial_accounts fa on fa.id = t.account_id
  left join public.transaction_annotations a on a.transaction_id = t.id
  where t.household_id = p_household_id and t.status = 'posted'
    and t.type in ('expense', 'refund')
    and t.occurred_on >= p_from and t.occurred_on < p_to
    and (fa.account_category = 'monthly_budget'
      or not public.budget_scoped(p_household_id))
  group by 1;
$$;

-- Disponible del presupuesto mensual. Igual que en
-- 20261113000000_distributions salvo:
-- - el saldo suma solo las cuentas del presupuesto (sin tarjetas);
-- - los pagos fijos de cuentas fuera del presupuesto no se restan;
-- - lo reservado en metas se cubre primero con las cuentas de fuera.
-- Devuelve además budget_scoped, outside_cents (saldo positivo de las
-- cuentas de fuera) y goals_saved_cents (todo lo reservado en metas).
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
  scoped boolean := public.budget_scoped(hid);
  balance bigint;
  outside bigint;
  next_income record;
  horizon date;
  items jsonb := '[]'::jsonb;
  committed bigint := 0;
  goals_saved bigint;
  goals_reserved bigint;
  personal_reserved bigint;
  ob record;
  account public.financial_accounts;
  due date;
  n int;
  gmf bigint;
begin
  select
    coalesce(sum((x ->> 'balance_cents')::bigint) filter (
      where not scoped or x ->> 'category' = 'monthly_budget'), 0),
    coalesce(sum(greatest((x ->> 'balance_cents')::bigint, 0)) filter (
      where scoped and x ->> 'category' <> 'monthly_budget'), 0)
  into balance, outside
  from jsonb_array_elements(snap -> 'accounts') x
  where x ->> 'kind' <> 'credit_card';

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
      and public.in_budget(hid, o.account_id)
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

  select coalesce(sum(c.amount_cents), 0) into goals_saved
  from public.goal_contributions c
  join public.financial_goals g on g.id = c.goal_id
  where g.household_id = hid and g.archived_at is null;
  goals_reserved := greatest(goals_saved - outside, 0);
  select coalesce(sum(r.amount_cents), 0) into personal_reserved
  from public.reservations r
  where r.household_id = hid and r.released_at is null;

  return jsonb_build_object(
    'today', today,
    'horizon_end', horizon,
    'next_income', case when next_income.date is null then null
      else jsonb_build_object('name', next_income.name, 'date', next_income.date,
        'amount_cents', next_income.amount_cents) end,
    'budget_scoped', scoped,
    'balance_cents', balance,
    'outside_cents', outside,
    'committed_cents', committed,
    'committed_items', (
      select coalesce(jsonb_agg(x order by x ->> 'due_date'), '[]'::jsonb)
      from jsonb_array_elements(items) x
    ),
    'reserved_cents', goals_reserved + personal_reserved,
    'goals_saved_cents', goals_saved,
    'goals_reserved_cents', goals_reserved,
    'personal_reserved_cents', personal_reserved,
    'available_cents', balance - committed - goals_reserved - personal_reserved
  );
end;
$$;

-- Datos de la proyección del presupuesto mensual. Igual que en
-- 20261117100000_loans salvo que los pagos fijos y el gasto variable son
-- solo los del presupuesto (el saldo ya lo es en available_money).
create or replace function public.projection_inputs()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  hid uuid := public.current_household_id();
  today date := public.bogota_today();
  m jsonb := public.available_money();
  first_day date;
begin
  select min(t.occurred_on) into first_day
  from public.transactions t
  where t.household_id = hid and t.status = 'posted';

  return jsonb_build_object(
    'today', today,
    'balance_cents', (m ->> 'balance_cents')::bigint,
    'reserved_cents', (m ->> 'reserved_cents')::bigint,
    'obligations', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', o.id, 'name', o.name, 'amount_cents', o.amount_cents,
        'frequency', o.frequency, 'anchor_due', o.anchor_due,
        'periods_done', o.periods_done,
        'gmf_cents', public.gmf_cents(o.amount_cents, a)
      ) order by o.anchor_due)
      from public.obligations o
      left join public.financial_accounts a on a.id = o.account_id
      where o.household_id = hid and o.archived_at is null
        and public.in_budget(hid, o.account_id)
    ), '[]'::jsonb),
    'incomes', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id, 'name', i.name, 'amount_cents', i.amount_cents,
        'frequency', i.frequency, 'anchor_date', i.anchor_date,
        'periods_done', i.periods_done
      ) order by i.anchor_date)
      from public.expected_incomes i
      where i.household_id = hid and i.archived_at is null
    ), '[]'::jsonb),
    'variable', jsonb_build_object(
      'spent_cents', coalesce((
        select sum(case t.type when 'refund' then -t.amount_cents else t.amount_cents end)
        from public.transactions t
        where t.household_id = hid and t.status = 'posted'
          and t.type in ('expense', 'refund')
          and t.occurred_on > today - 90 and t.occurred_on <= today
          and public.in_budget(hid, t.account_id)
          and not exists (
            select 1 from public.obligation_payments p where p.transaction_id = t.id
          )
      ), 0),
      'days', case when first_day is null then 0
        else least(90, today - first_day + 1) end
    ),
    'budgets_cents', coalesce((
      select sum((l ->> 'limit_cents')::bigint)
      from jsonb_array_elements(public.budget_overview() -> 'lines') l
    ), 0),
    'loans', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', l.id, 'borrower', l.borrower_name,
        'pending_cents', public.loan_pending_cents(l.id), 'due_on', l.due_on
      ) order by l.due_on nulls last, l.lent_on)
      from public.loans l
      where l.household_id = hid and l.status = 'active'
    ), '[]'::jsonb),
    'recent_spend', coalesce((
      select jsonb_agg(jsonb_build_object('category', s.category, 'cents', s.cents)
        order by s.cents desc)
      from public.category_spend(hid, today - 29, today + 1) s
      where s.cents > 0
    ), '[]'::jsonb)
  );
end;
$$;

-- Edita un ingreso o gasto vigente. No crea otro movimiento: lo corrige en
-- su sitio, y el saldo de la cuenta anterior y el de la nueva se recalculan
-- solos porque salen de los movimientos.
-- - Registrado a mano: valor, cuenta, fecha y descripción.
-- - Llegado del banco (correo o extracto): solo la cuenta; el valor, la
--   fecha y la descripción del banco se conservan (imported_locked).
-- - Si está atado a un pago fijo, un ingreso esperado o un reparto, el valor
--   no cambia (linked_movement): esos registros guardan el suyo.
-- Errores: transaction_not_found, not_editable, imported_locked,
-- linked_movement, invalid_amount, invalid_date, account_not_found.
create function public.edit_transaction(
  p_transaction_id uuid,
  p_account_id uuid,
  p_amount_cents bigint,
  p_occurred_on date,
  p_description text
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
  account public.financial_accounts;
  description text;
  changes jsonb := '{}'::jsonb;
begin
  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.status <> 'posted' or tx.type not in ('income', 'expense') then
    raise exception 'not_editable';
  end if;
  account := public.household_account(p_account_id);

  if tx.source <> 'manual' and (
    p_amount_cents is distinct from tx.amount_cents
    or p_occurred_on is distinct from tx.occurred_on
  ) then
    raise exception 'imported_locked';
  end if;
  -- La descripción del banco no se toca.
  description := case when tx.source = 'manual'
    then trim(coalesce(p_description, '')) else tx.description_original end;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  if p_occurred_on is null or p_occurred_on > public.bogota_today() then
    raise exception 'invalid_date';
  end if;
  if char_length(description) > 500 then
    raise exception 'invalid_description';
  end if;
  if p_amount_cents <> tx.amount_cents and (
    exists (select 1 from public.obligation_payments p where p.transaction_id = tx.id)
    or exists (select 1 from public.income_receipts r where r.transaction_id = tx.id)
    or exists (select 1 from public.distributions d where d.transaction_id = tx.id)
  ) then
    raise exception 'linked_movement';
  end if;

  if account.id <> tx.account_id then
    changes := changes || jsonb_build_object(
      'account_id', jsonb_build_array(tx.account_id, account.id));
  end if;
  if p_amount_cents <> tx.amount_cents then
    changes := changes || jsonb_build_object(
      'amount_cents', jsonb_build_array(tx.amount_cents, p_amount_cents));
  end if;
  if p_occurred_on <> tx.occurred_on then
    changes := changes || jsonb_build_object(
      'occurred_on', jsonb_build_array(tx.occurred_on, p_occurred_on));
  end if;
  if description <> tx.description_original then
    changes := changes || jsonb_build_object(
      'description', jsonb_build_array(tx.description_original, description));
  end if;
  if changes = '{}'::jsonb then
    return;
  end if;

  update public.transactions t set
    account_id = account.id,
    amount_cents = p_amount_cents,
    occurred_on = p_occurred_on,
    description_original = description,
    merchant_normalized = case when description = tx.description_original
      then tx.merchant_normalized else public.normalize_merchant(description) end
  where t.id = tx.id;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'transaction_edited', jsonb_build_object(
    'transaction_id', tx.id, 'source', tx.source, 'changes', changes
  ));
end;
$$;

revoke execute on function public.budget_scoped(uuid) from public, anon, authenticated;
revoke execute on function public.in_budget(uuid, uuid) from public, anon, authenticated;
revoke execute on function public.edit_transaction(uuid, uuid, bigint, date, text)
  from public, anon;
grant execute on function public.edit_transaction(uuid, uuid, bigint, date, text)
  to authenticated;
