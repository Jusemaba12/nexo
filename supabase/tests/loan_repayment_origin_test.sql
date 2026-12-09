-- Prueba de las devoluciones de préstamos (ADR-025): prestar desde
-- Presupuesto, Ahorros o Bolsillo y recibir abonos parciales, varios hasta
-- completar o el pago total; cada abono vuelve a la cuenta de origen, baja lo
-- pendiente, queda en el historial y no cuenta como gasto ni ingreso del
-- mes ni sube el disponible del presupuesto; ninguna otra cuenta cambia; un
-- ingreso del banco se reparte entre varios préstamos sin contar dos veces
-- (la suma tiene que cuadrar, no pasa de lo pendiente, con la misma clave no
-- se repite). Pegar en el SQL Editor después de aplicar las migraciones; lo
-- deshace todo al final. Si todo va bien devuelve una fila con
-- «Devoluciones: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000af', 'a@nexo.test');

create temporary table rep_test (name text primary key, value text) on commit drop;
grant all on rep_test to authenticated;

create function pg_temp.balances() returns jsonb language sql as $$
  select jsonb_object_agg(x ->> 'name', (x ->> 'balance_cents')::bigint)
  from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x;
$$;
create function pg_temp.loan(p_id uuid) returns jsonb language sql as $$
  select x from jsonb_array_elements(public.household_loans() -> 'loans') x
  where x ->> 'id' = p_id::text;
$$;
-- Ingresos y gastos del mes (sin préstamos) y el disponible del presupuesto.
create function pg_temp.flows() returns text language sql as $$
  select (public.financial_snapshot() ->> 'income_cents') || '/'
    || (public.financial_snapshot() ->> 'expense_cents') || '/'
    || (public.available_money() ->> 'balance_cents');
$$;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000af';
  today date := public.bogota_today();
  budget uuid;
  savings uuid;
  pocket uuid;
  bal jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  budget := public.create_account('Presupuesto', 'Banco', 'savings', 200000000,
    null, 'monthly_budget');
  savings := public.create_account('Ahorros', 'Banco', 'savings', 500000000,
    null, 'savings');
  pocket := public.create_account('Bolsillo', 'Banco', 'savings', 100000000,
    null, 'other');
  insert into rep_test values ('budget', budget), ('savings', savings),
    ('pocket', pocket);
  -- El saldo inicial queda antes de los préstamos.
  perform pg_sleep(0.02);

  -- Préstamos desde cada cuenta.
  insert into rep_test values
    ('l_budget', public.create_loan('Ana', 40000000, budget, today, null, '', '',
      'rep-loan-budget')),
    ('l_savings', public.create_loan('Luis', 100000000, savings, today, null, '',
      '', 'rep-loan-savings')),
    ('l_pocket', public.create_loan('Hermano', 50000000, pocket, today, null, '',
      '', 'rep-loan-pocket'));
  bal := pg_temp.balances();
  if (bal ->> 'Presupuesto')::bigint <> 160000000
      or (bal ->> 'Ahorros')::bigint <> 400000000
      or (bal ->> 'Bolsillo')::bigint <> 50000000 then
    raise exception 'al prestar: %', bal;
  end if;
end;
$$;

-- 1-3, 6-9. Abonos parciales: cada uno a su cuenta de origen.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000af';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from rep_test where name = 'budget');
  savings uuid := (select value::uuid from rep_test where name = 'savings');
  pocket uuid := (select value::uuid from rep_test where name = 'pocket');
  l_budget uuid := (select value::uuid from rep_test where name = 'l_budget');
  l_savings uuid := (select value::uuid from rep_test where name = 'l_savings');
  l_pocket uuid := (select value::uuid from rep_test where name = 'l_pocket');
  before_flows text;
  bal jsonb;
  l jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  before_flows := pg_temp.flows();

  perform public.record_loan_repayment(l_pocket, 20000000, pocket, today, '',
    'rep-pocket-1');
  perform public.record_loan_repayment(l_savings, 30000000, savings, today, '',
    'rep-savings-1');
  perform public.record_loan_repayment(l_budget, 10000000, budget, today, '',
    'rep-budget-1');
  bal := pg_temp.balances();
  if (bal ->> 'Presupuesto')::bigint <> 170000000
      or (bal ->> 'Ahorros')::bigint <> 430000000
      or (bal ->> 'Bolsillo')::bigint <> 70000000 then
    raise exception 'abonos parciales: %', bal;
  end if;
  l := pg_temp.loan(l_pocket);
  if (l ->> 'pending_cents')::bigint <> 30000000 or l ->> 'status' <> 'partial'
      or not exists (select 1 from jsonb_array_elements(l -> 'events') e
        where e ->> 'kind' = 'repayment' and e ->> 'account_id' = pocket::text
          and (e ->> 'amount_cents')::bigint = 20000000) then
    raise exception 'préstamo del bolsillo: %', l;
  end if;
  if (pg_temp.loan(l_savings) ->> 'pending_cents')::bigint <> 70000000
      or (pg_temp.loan(l_budget) ->> 'pending_cents')::bigint <> 30000000 then
    raise exception 'pendientes: %, %', pg_temp.loan(l_savings), pg_temp.loan(l_budget);
  end if;
  -- El abono al presupuesto sube su saldo, pero no es ingreso ni gasto: los
  -- totales del mes no cambian (el disponible sí, por el saldo).
  if split_part(pg_temp.flows(), '/', 1) <> split_part(before_flows, '/', 1)
      or split_part(pg_temp.flows(), '/', 2) <> split_part(before_flows, '/', 2) then
    raise exception 'contó como ingreso o gasto: % → %', before_flows, pg_temp.flows();
  end if;

  -- Un abono a otra cuenta no vale y no cambia nada.
  begin
    perform public.record_loan_repayment(l_pocket, 1000000, budget, today, '',
      'rep-pocket-otra');
    raise exception 'aceptó un abono a otra cuenta';
  exception when others then
    if sqlerrm <> 'not_source_account' then raise; end if;
  end;
  if pg_temp.balances() <> bal then
    raise exception 'el abono rechazado cambió saldos';
  end if;

  -- 4. Pago total del préstamo del presupuesto.
  perform public.record_loan_repayment(l_budget, 30000000, budget, today,
    'Pagó todo', 'rep-budget-2');
  l := pg_temp.loan(l_budget);
  if l ->> 'status' <> 'repaid' or (l ->> 'pending_cents')::bigint <> 0
      or (pg_temp.balances() ->> 'Presupuesto')::bigint <> 200000000 then
    raise exception 'pago total: %, %', l, pg_temp.balances();
  end if;

  -- 5. Varios abonos hasta completar el de ahorros.
  perform public.record_loan_repayment(l_savings, 50000000, savings, today, '',
    'rep-savings-2');
  perform public.record_loan_repayment(l_savings, 20000000, savings, today, '',
    'rep-savings-3');
  l := pg_temp.loan(l_savings);
  if l ->> 'status' <> 'repaid' or (l ->> 'recovered_cents')::bigint <> 100000000
      or (pg_temp.balances() ->> 'Ahorros')::bigint <> 500000000
      or (select count(*) from jsonb_array_elements(l -> 'events') e
        where e ->> 'kind' = 'repayment') <> 3 then
    raise exception 'varios abonos: %', l;
  end if;
  if split_part(pg_temp.flows(), '/', 1) <> split_part(before_flows, '/', 1)
      or split_part(pg_temp.flows(), '/', 2) <> split_part(before_flows, '/', 2) then
    raise exception 'los abonos contaron en el mes: %', pg_temp.flows();
  end if;
end;
$$;

-- Un ingreso del banco que paga varios préstamos se reparte, sin contar dos
-- veces.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000af';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from rep_test where name = 'budget');
  pocket uuid := (select value::uuid from rep_test where name = 'pocket');
  l_pocket uuid := (select value::uuid from rep_test where name = 'l_pocket');
  l_small uuid;
  income uuid;
  before_bal jsonb;
  before_income bigint;
  bal jsonb;
  n int;
  l jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  l_small := public.create_loan('Hermano', 8000000, pocket, today, null, '', '',
    'rep-loan-small');
  insert into rep_test values ('l_small', l_small);
  before_bal := pg_temp.balances();
  before_income := (public.financial_snapshot() ->> 'income_cents')::bigint;

  -- La transferencia llega al presupuesto (la cuenta del banco) por 380.000.
  income := public.create_manual_transaction(budget, 'income', 38000000, today,
    'Transferencia de hermano', null, '', 'rep-income-01');
  if (public.financial_snapshot() ->> 'income_cents')::bigint
      <> before_income + 38000000 then
    raise exception 'el ingreso no contó';
  end if;
  insert into rep_test values ('income', income);

  -- No cuadra con el ingreso.
  begin
    perform public.record_loan_repayments_from_income(income, jsonb_build_array(
      jsonb_build_object('loan_id', l_pocket, 'amount_cents', 30000000)),
      'rep-split-mal');
    raise exception 'aceptó un reparto que no cuadra';
  exception when others then
    if sqlerrm <> 'amount_mismatch' then raise; end if;
  end;
  -- Pasa de lo pendiente de un préstamo: no queda nada a medias.
  begin
    perform public.record_loan_repayments_from_income(income, jsonb_build_array(
      jsonb_build_object('loan_id', l_pocket, 'amount_cents', 28000000),
      jsonb_build_object('loan_id', l_small, 'amount_cents', 10000000)),
      'rep-split-demas');
    raise exception 'aceptó más de lo pendiente';
  exception when others then
    if sqlerrm <> 'over_pending' then raise; end if;
  end;
  if (select status from public.transactions where id = income) <> 'posted'
      or (pg_temp.loan(l_pocket) ->> 'pending_cents')::bigint <> 30000000 then
    raise exception 'el reparto fallido dejó cambios';
  end if;

  n := public.record_loan_repayments_from_income(income, jsonb_build_array(
    jsonb_build_object('loan_id', l_pocket, 'amount_cents', 30000000),
    jsonb_build_object('loan_id', l_small, 'amount_cents', 8000000)),
    'rep-split-01');
  if n <> 2 then
    raise exception 'abonos creados: %', n;
  end if;
  -- Repetir con la misma clave no duplica.
  if public.record_loan_repayments_from_income(income, jsonb_build_array(
      jsonb_build_object('loan_id', l_pocket, 'amount_cents', 30000000),
      jsonb_build_object('loan_id', l_small, 'amount_cents', 8000000)),
      'rep-split-01') <> 2 then
    raise exception 'la misma clave repitió el reparto';
  end if;

  bal := pg_temp.balances();
  -- El dinero vuelve al bolsillo (origen), no al presupuesto donde llegó, y
  -- el ingreso deja de contar.
  if (bal ->> 'Bolsillo')::bigint <> (before_bal ->> 'Bolsillo')::bigint + 38000000
      or (bal ->> 'Presupuesto')::bigint <> (before_bal ->> 'Presupuesto')::bigint
      or (bal ->> 'Ahorros')::bigint <> (before_bal ->> 'Ahorros')::bigint
      or (public.financial_snapshot() ->> 'income_cents')::bigint <> before_income
      or (select status from public.transactions where id = income) <> 'reversed' then
    raise exception 'repartir el ingreso: % → %', before_bal, bal;
  end if;
  l := pg_temp.loan(l_pocket);
  if l ->> 'status' <> 'repaid' or pg_temp.loan(l_small) ->> 'status' <> 'repaid'
      or not exists (select 1 from jsonb_array_elements(l -> 'events') e
        where e ->> 'kind' = 'repayment' and (e ->> 'amount_cents')::bigint = 30000000
          and e ->> 'description' = 'Transferencia de hermano') then
    raise exception 'préstamos tras el reparto: %', l;
  end if;
  -- Ya no se puede repartir otra vez ni usar para otro préstamo.
  begin
    perform public.record_loan_repayments_from_income(income, jsonb_build_array(
      jsonb_build_object('loan_id', l_pocket, 'amount_cents', 38000000)),
      'rep-split-02');
    raise exception 'repartió dos veces el mismo ingreso';
  exception when others then
    if sqlerrm <> 'not_convertible' then raise; end if;
  end;
end;
$$;

-- Historial y auditoría.
do $$
declare
  income uuid := (select value::uuid from rep_test where name = 'income');
  n int;
begin
  select count(*) into n from public.loan_events e
  where e.kind = 'repayment' and e.details ->> 'from_transaction_id' = income::text;
  if n <> 2 then
    raise exception 'historial del reparto: %', n;
  end if;
  select count(*) into n from public.audit_logs g
  where g.action = 'income_to_loan_repayments'
    and g.details ->> 'transaction_id' = income::text;
  if n <> 1 then
    raise exception 'auditoría del reparto: %', n;
  end if;
  select count(*) into n from public.transactions t
  where t.type = 'loan_repayment' and t.status = 'posted';
  if n <> 8 then
    raise exception 'movimientos de abono: %', n;
  end if;
end;
$$;

select 'Devoluciones: todo correcto' as resultado;

rollback;
