-- Prueba de la cuenta de origen (ADR-022): cada movimiento afecta solo el
-- saldo de su cuenta; los presupuestos y el disponible cuentan solo las
-- cuentas de presupuesto mensual (sumadas si son varias, con la
-- clasificación de hoy); transferencias y préstamos no son gasto; editar
-- valor o cuenta recalcula todo sin duplicar; lo del banco solo cambia de
-- cuenta; lo reservado en metas se cubre primero con Ahorros; otro hogar
-- no puede editar. Pegar en el SQL Editor después de aplicar las
-- migraciones; lo deshace todo al final. Si todo va bien devuelve una fila
-- con «Cuenta de origen: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000ab', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000cb', 'c@nexo.test');

create temporary table src_test (name text primary key, value text) on commit drop;
grant all on src_test to authenticated;

-- Hogar A: Presupuesto mensual con 2.000.000 y Ahorros con 5.000.000.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  budget uuid;
  savings uuid;
  before_id uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');

  -- Sin cuenta de presupuesto mensual todo cuenta, como antes.
  savings := public.create_account('Ahorros', 'Banco', 'savings', 500000000,
    null, 'savings');
  perform pg_sleep(0.02);
  before_id := public.create_manual_transaction(savings, 'expense', 10000000,
    today, 'Antes', 'food', '', 'src-antes-00');
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 10000000 then
    raise exception 'sin presupuesto mensual debe contar todo: %', public.budget_overview();
  end if;
  if (public.available_money() ->> 'budget_scoped')::boolean then
    raise exception 'sin presupuesto mensual no se separa';
  end if;
  perform public.reverse_transaction(before_id);

  budget := public.create_account('Presupuesto', 'Banco', 'savings', 200000000,
    null, 'monthly_budget');
  perform pg_sleep(0.02);

  -- Los cuatro movimientos del ejemplo.
  perform public.create_manual_transaction(budget, 'expense', 20000000, today,
    'Mercado', 'food', '', 'src-mercado-1');
  perform public.create_manual_transaction(savings, 'expense', 30000000, today,
    'Compra de tecnología', 'shopping', '', 'src-tecno-01');
  perform public.create_manual_transaction(budget, 'expense', 10000000, today,
    'Transporte', 'transport', '', 'src-transp-1');
  perform public.create_manual_transaction(savings, 'expense', 50000000, today,
    'Viaje', 'entertainment', '', 'src-viaje-01');

  insert into src_test values ('budget', budget), ('savings', savings);
end;
$$;

-- Saldos, presupuestos y disponible del ejemplo.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  budget uuid := (select value::uuid from src_test where name = 'budget');
  savings uuid := (select value::uuid from src_test where name = 'savings');
  snap jsonb;
  m jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  snap := public.financial_snapshot();
  if (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = budget::text) <> 170000000 then
    raise exception 'presupuesto debe quedar en 1.700.000: %', snap;
  end if;
  if (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = savings::text) <> 420000000 then
    raise exception 'ahorros debe quedar en 4.200.000: %', snap;
  end if;
  if (snap ->> 'total_cents')::bigint <> 590000000 then
    raise exception 'total debe ser 5.900.000: %', snap ->> 'total_cents';
  end if;
  -- El mes del hogar suma todo una sola vez (100.000 de antes está anulado).
  if (snap ->> 'expense_cents')::bigint <> 110000000 then
    raise exception 'gasto del mes del hogar: %', snap ->> 'expense_cents';
  end if;
  -- Los presupuestos solo ven Mercado y Transporte.
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 30000000 then
    raise exception 'presupuestos deben ver 300.000: %', public.budget_overview();
  end if;
  m := public.available_money();
  if not (m ->> 'budget_scoped')::boolean
      or (m ->> 'balance_cents')::bigint <> 170000000
      or (m ->> 'outside_cents')::bigint <> 420000000 then
    raise exception 'disponible solo del presupuesto: %', m;
  end if;
end;
$$;

-- Transferencias y préstamos no son gasto; anular revierte solo su cuenta.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from src_test where name = 'budget');
  savings uuid := (select value::uuid from src_test where name = 'savings');
  viaje uuid := (select t.id from public.transactions t
    where t.idempotency_key = 'manual:src-viaje-01');
  snap jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_transfer(savings, budget, 50000000, today, 'Paso', '',
    'src-transf-01');
  perform public.create_loan('Pedro', 5000000, budget, today, null, 'Préstamo',
    '', 'src-loan-001');
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 30000000 then
    raise exception 'transferencia o préstamo contó como gasto: %', public.budget_overview();
  end if;
  snap := public.financial_snapshot();
  if (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = budget::text) <> 215000000
    or (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = savings::text) <> 370000000 then
    raise exception 'saldos tras transferencia y préstamo: %', snap;
  end if;

  perform public.reverse_transaction(viaje);
  snap := public.financial_snapshot();
  if (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = savings::text) <> 420000000
    or (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = budget::text) <> 215000000 then
    raise exception 'anular debe tocar solo Ahorros: %', snap;
  end if;
end;
$$;

-- Editar: cambiar la cuenta y el valor recalcula saldos y presupuestos.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from src_test where name = 'budget');
  savings uuid := (select value::uuid from src_test where name = 'savings');
  tecno uuid := (select t.id from public.transactions t
    where t.idempotency_key = 'manual:src-tecno-01');
  snap jsonb;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);

  -- Tecnología pasa de Ahorros al presupuesto.
  perform public.edit_transaction(tecno, budget, 30000000, today,
    'Compra de tecnología');
  snap := public.financial_snapshot();
  if (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = budget::text) <> 185000000
    or (select (x ->> 'balance_cents')::bigint from jsonb_array_elements(snap -> 'accounts') x
      where x ->> 'id' = savings::text) <> 450000000 then
    raise exception 'saldos al cambiar la cuenta: %', snap;
  end if;
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 60000000 then
    raise exception 'presupuestos al cambiar la cuenta: %', public.budget_overview();
  end if;

  -- Y vale 250.000.
  perform public.edit_transaction(tecno, budget, 25000000, today,
    ' Computador ');
  if (select (x ->> 'balance_cents')::bigint
      from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x
      where x ->> 'id' = budget::text) <> 190000000 then
    raise exception 'saldo al cambiar el valor';
  end if;
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 55000000 then
    raise exception 'presupuestos al cambiar el valor: %', public.budget_overview();
  end if;
  -- Las tablas no se leen con el rol de la app: se revisan como postgres.
  reset role;
  select count(*) into n from public.transactions t
  where t.idempotency_key = 'manual:src-tecno-01'
    and t.description_original = 'Computador' and t.merchant_normalized <> '';
  if n <> 1 then
    raise exception 'la edición no debe duplicar el movimiento';
  end if;
  select count(*) into n from public.transactions t
  where t.account_id in (budget, savings) and t.type = 'expense'
    and t.status = 'posted';
  if n <> 3 then
    raise exception 'gastos vigentes: % (esperado 3)', n;
  end if;
  select count(*) into n from public.audit_logs l
  where l.action = 'transaction_edited' and (l.details ->> 'transaction_id')::uuid = tecno;
  if n <> 2 then
    raise exception 'auditoría de ediciones: %', n;
  end if;
  -- Sin cambios no queda nada en auditoría.
  perform public.edit_transaction(tecno, budget, 25000000, today, 'Computador');
  select count(*) into n from public.audit_logs l
  where l.action = 'transaction_edited' and (l.details ->> 'transaction_id')::uuid = tecno;
  if n <> 2 then
    raise exception 'guardar sin cambios no debe auditar';
  end if;

  -- Errores.
  begin
    perform public.edit_transaction(tecno, budget, 0, today, '');
    raise exception 'aceptó valor cero';
  exception when others then
    if sqlerrm <> 'invalid_amount' then raise; end if;
  end;
  begin
    perform public.edit_transaction(tecno, budget, 100, today + 1, '');
    raise exception 'aceptó fecha futura';
  exception when others then
    if sqlerrm <> 'invalid_date' then raise; end if;
  end;
  begin
    perform public.edit_transaction((select t.id from public.transactions t
      where t.idempotency_key = 'manual:src-viaje-01'), budget, 100, today, '');
    raise exception 'editó un anulado';
  exception when others then
    if sqlerrm <> 'not_editable' then raise; end if;
  end;
  begin
    perform public.edit_transaction((select t.id from public.transactions t
      where t.type = 'transfer' and t.direction = 'out'
        and t.account_id in (budget, savings) limit 1),
      budget, 100, today, '');
    raise exception 'editó una transferencia';
  exception when others then
    if sqlerrm <> 'not_editable' then raise; end if;
  end;
end;
$$;

-- Un movimiento del banco: solo cambia de cuenta.
do $$
declare
  budget uuid := (select value::uuid from src_test where name = 'budget');
  today date := public.bogota_today();
begin
  insert into public.transactions (household_id, account_id, source,
    idempotency_key, description_original, merchant_normalized, amount_cents,
    type, direction, occurred_on, occurred_at)
  select a.household_id, a.id, 'email_alert', 'email:src-1', 'COMPRA EXITO',
    'exito', 4000000, 'expense', 'out', today, clock_timestamp()
  from public.financial_accounts a where a.id = budget;
end;
$$;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from src_test where name = 'budget');
  savings uuid := (select value::uuid from src_test where name = 'savings');
  bank uuid := (select t.id from public.transactions t
    where t.idempotency_key = 'email:src-1');
  tx public.transactions;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 59000000 then
    raise exception 'el del banco debe contar en el presupuesto';
  end if;
  begin
    perform public.edit_transaction(bank, budget, 3000000, today, 'COMPRA EXITO');
    raise exception 'cambió el valor de uno del banco';
  exception when others then
    if sqlerrm <> 'imported_locked' then raise; end if;
  end;
  begin
    perform public.edit_transaction(bank, budget, 4000000, today - 1, 'COMPRA EXITO');
    raise exception 'cambió la fecha de uno del banco';
  exception when others then
    if sqlerrm <> 'imported_locked' then raise; end if;
  end;
  -- La descripción que mande la app se ignora: la del banco se conserva.
  perform public.edit_transaction(bank, savings, 4000000, today, 'otra cosa');
  reset role;
  select * into tx from public.transactions t where t.id = bank;
  if tx.account_id <> savings or tx.amount_cents <> 4000000
      or tx.description_original <> 'COMPRA EXITO' then
    raise exception 'el del banco debe cambiar solo de cuenta: %', row_to_json(tx);
  end if;
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 55000000 then
    raise exception 'el del banco en Ahorros no cuenta en el presupuesto';
  end if;
end;
$$;

-- Varias cuentas de presupuesto se suman; reclasificar recalcula hacia atrás.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from src_test where name = 'budget');
  savings uuid := (select value::uuid from src_test where name = 'savings');
  cash uuid;
  m jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  cash := public.create_account('Efectivo', '', 'cash', 10000000, null,
    'monthly_budget');
  perform pg_sleep(0.02);
  perform public.create_manual_transaction(cash, 'expense', 2000000, today,
    'Almuerzo', 'food', '', 'src-almuerzo');
  m := public.available_money();
  -- 1.900.000 + 80.000 de efectivo.
  if (m ->> 'balance_cents')::bigint <> 198000000 then
    raise exception 'dos cuentas de presupuesto se suman: %', m;
  end if;
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 57000000 then
    raise exception 'gasto de dos cuentas de presupuesto: %', public.budget_overview();
  end if;

  -- Ahorros pasa a ser de presupuesto: su gasto (Éxito, 40.000) cuenta.
  perform public.update_account(savings, 'Ahorros', 'Banco', 'monthly_budget');
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 61000000 then
    raise exception 'reclasificar a presupuesto: %', public.budget_overview();
  end if;
  -- Y vuelve a Ahorros.
  perform public.update_account(savings, 'Ahorros', 'Banco', 'savings');
  if (public.budget_overview() ->> 'unbudgeted_spent_cents')::bigint <> 57000000 then
    raise exception 'reclasificar a ahorros: %', public.budget_overview();
  end if;
  insert into src_test values ('cash', cash);
end;
$$;

-- Pagos fijos de Ahorros no se restan; metas se cubren primero con Ahorros.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  budget uuid := (select value::uuid from src_test where name = 'budget');
  savings uuid := (select value::uuid from src_test where name = 'savings');
  goal uuid;
  m jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.save_obligation(null, 'Arriendo', 100000000, 'housing',
    'monthly', today, budget);
  perform public.save_obligation(null, 'Seguro', 30000000, 'health',
    'monthly', today, savings);
  m := public.available_money();
  if (m ->> 'committed_cents')::bigint <> 100400000 then
    raise exception 'solo el arriendo (con 4x1000) se resta: %', m;
  end if;

  goal := public.save_goal(null, 'Viaje', 'travel', 900000000, null);
  perform public.add_goal_contribution(goal, 300000000, '');
  m := public.available_money();
  -- Ahorros tiene 4.460.000: cubre los 3.000.000 de la meta.
  if (m ->> 'goals_saved_cents')::bigint <> 300000000
      or (m ->> 'goals_reserved_cents')::bigint <> 0
      or (m ->> 'available_cents')::bigint
        <> (m ->> 'balance_cents')::bigint - (m ->> 'committed_cents')::bigint then
    raise exception 'la meta la cubre Ahorros: %', m;
  end if;
  perform public.add_goal_contribution(goal, 500000000, '');
  m := public.available_money();
  -- 8.000.000 en metas − 4.460.000 de Ahorros = 3.540.000 del presupuesto.
  if (m ->> 'goals_reserved_cents')::bigint <> 354000000 then
    raise exception 'lo que no cubre Ahorros se resta: %', m;
  end if;

  -- La proyección usa el mismo alcance.
  if jsonb_array_length(public.projection_inputs() -> 'obligations') <> 1 then
    raise exception 'la proyección debe llevar solo el arriendo: %',
      public.projection_inputs() -> 'obligations';
  end if;
end;
$$;

-- Otro hogar no puede editar ni mover a sus cuentas.
do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000cb';
  today date := public.bogota_today();
  tecno uuid := (select t.id from public.transactions t
    where t.idempotency_key = 'manual:src-tecno-01');
  budget uuid := (select value::uuid from src_test where name = 'budget');
  mine uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  mine := public.create_account('Mía', '', 'cash', 0);
  insert into src_test values ('other', mine);
  begin
    perform public.edit_transaction(tecno, mine, 100, today, '');
    raise exception 'otro hogar editó';
  exception when others then
    if sqlerrm <> 'transaction_not_found' then raise; end if;
  end;
end;
$$;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  tecno uuid;
  other uuid := (select value::uuid from src_test where name = 'other');
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  tecno := (select t.id from public.transactions t
    where t.idempotency_key = 'manual:src-tecno-01');
  begin
    perform public.edit_transaction(tecno, other, 25000000, today, 'Computador');
    raise exception 'movió a una cuenta de otro hogar';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;
end;
$$;

select 'Cuenta de origen: todo correcto' as resultado;

rollback;
