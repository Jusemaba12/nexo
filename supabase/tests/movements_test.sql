-- Prueba de la gestión de movimientos (ADR-026): dividir un gasto entre
-- cuentas (cada una baja su parte, el presupuesto por categoría solo cuenta
-- la parte de Presupuesto mensual, los totales del mes no se duplican),
-- volver a dividir, transferencia desde varias cuentas (no es gasto ni
-- ingreso), eliminar un movimiento dividido, una transferencia, uno con
-- pago fijo y uno de un préstamo (no se puede), y la hora en la lista.
-- Pegar en el SQL Editor después de aplicar las migraciones; lo deshace
-- todo al final. Si todo va bien devuelve una fila con
-- «Movimientos: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000b1', 'm@nexo.test');

create temporary table mov_test (name text primary key, value text) on commit drop;
grant all on mov_test to authenticated;

create function pg_temp.balances() returns jsonb language sql as $$
  select jsonb_object_agg(x ->> 'name', (x ->> 'balance_cents')::bigint)
  from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x;
$$;
create function pg_temp.flows() returns text language sql as $$
  select (public.financial_snapshot() ->> 'income_cents') || '/'
    || (public.financial_snapshot() ->> 'expense_cents');
$$;
create function pg_temp.food_spent() returns bigint language sql as $$
  select (l ->> 'spent_cents')::bigint
  from jsonb_array_elements(public.budget_overview() -> 'lines') l
  where l ->> 'category' = 'food';
$$;
create function pg_temp.v(p_name text) returns uuid language sql as $$
  select value::uuid from mov_test where name = p_name;
$$;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000b1';
  today date := public.bogota_today();
  budget uuid;
  savings uuid;
  pocket uuid;
  tx uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar M');
  budget := public.create_account('Presupuesto', 'Banco', 'savings', 300000000,
    null, 'monthly_budget');
  savings := public.create_account('Ahorros', 'Banco', 'savings', 500000000,
    null, 'savings');
  pocket := public.create_account('Bolsillo', 'Banco', 'savings', 200000000,
    null, 'other');
  insert into mov_test values ('budget', budget), ('savings', savings),
    ('pocket', pocket);
  perform pg_sleep(0.02);
  perform public.set_budget('food', 500000000);

  -- 1. Un gasto de una sola cuenta.
  tx := public.create_manual_transaction(budget, 'expense', 10000000, today,
    'Panadería', 'food', '', 'mov-single-1');
  if (pg_temp.balances() ->> 'Presupuesto')::bigint <> 290000000
      or pg_temp.flows() <> '0/10000000' or pg_temp.food_spent() <> 10000000 then
    raise exception 'gasto simple: % %', pg_temp.balances(), pg_temp.flows();
  end if;

  -- 2. Un gasto de 2.000.000 dividido: 1.000.000 Bolsillo, 500.000 Ahorros,
  -- 500.000 Presupuesto.
  tx := public.create_manual_transaction(budget, 'expense', 200000000, today,
    'Mercado grande', 'food', 'quincena', 'mov-split-1');
  insert into mov_test values ('split_tx', tx);
  perform pg_sleep(0.02);
  begin
    perform public.split_transaction(tx, jsonb_build_array(
      jsonb_build_object('account_id', pocket, 'amount_cents', 100000000),
      jsonb_build_object('account_id', savings, 'amount_cents', 50000000)
    ), 'mov-split-short');
    raise exception 'aceptó una división que no cuadra';
  exception when raise_exception then
    if sqlerrm <> 'amount_mismatch' then raise; end if;
  end;
  insert into mov_test values ('split_id', public.split_transaction(tx,
    jsonb_build_array(
      jsonb_build_object('account_id', pocket, 'amount_cents', 100000000),
      jsonb_build_object('account_id', savings, 'amount_cents', 50000000),
      jsonb_build_object('account_id', budget, 'amount_cents', 50000000)
    ), 'mov-split-ok'));
end;
$$;

do $$
declare
  bal jsonb := pg_temp.balances();
  sid uuid := pg_temp.v('split_id');
  n int;
begin
  if (bal ->> 'Presupuesto')::bigint <> 240000000
      or (bal ->> 'Ahorros')::bigint <> 450000000
      or (bal ->> 'Bolsillo')::bigint <> 100000000 then
    raise exception 'al dividir: %', bal;
  end if;
  -- El gasto del mes cuenta el total una vez; el presupuesto por categoría,
  -- solo la parte de Presupuesto mensual.
  if pg_temp.flows() <> '0/210000000' or pg_temp.food_spent() <> 60000000 then
    raise exception 'totales al dividir: % %', pg_temp.flows(), pg_temp.food_spent();
  end if;
  -- La lista: tres partes, sin el original; con la categoría y la nota.
  select count(*) into n from public.household_transactions(500) t
  where t.split_id = sid and t.status = 'posted' and t.category = 'food'
    and t.note = 'quincena';
  if n <> 3 or exists (select 1 from public.household_transactions(500) t
      where t.id = pg_temp.v('split_tx')) then
    raise exception 'lista al dividir: %', n;
  end if;
  -- Con la misma clave no se repite.
  if public.split_transaction(pg_temp.v('split_tx'), '[]'::jsonb, 'mov-split-ok')
      <> sid then
    raise exception 'la misma clave dividió otra vez';
  end if;
end;
$$;

-- 4. Volver a dividir desde una parte: 1.500.000 Bolsillo, 500.000 Ahorros.
do $$
declare
  part uuid;
  bal jsonb;
begin
  select t.id into part from public.household_transactions(500) t
  where t.split_id = pg_temp.v('split_id') limit 1;
  perform public.split_transaction(part, jsonb_build_array(
    jsonb_build_object('account_id', pg_temp.v('pocket'), 'amount_cents', 150000000),
    jsonb_build_object('account_id', pg_temp.v('savings'), 'amount_cents', 50000000)
  ), 'mov-split-again');
  bal := pg_temp.balances();
  if (bal ->> 'Presupuesto')::bigint <> 290000000
      or (bal ->> 'Ahorros')::bigint <> 450000000
      or (bal ->> 'Bolsillo')::bigint <> 50000000
      or pg_temp.flows() <> '0/210000000' or pg_temp.food_spent() <> 10000000 then
    raise exception 'al volver a dividir: % % %', bal, pg_temp.flows(),
      pg_temp.food_spent();
  end if;
  -- Una parte no cambia de valor suelta.
  reset role;
  begin
    update public.transactions set amount_cents = 1 where id = part;
    raise exception 'cambió el valor de una parte';
  exception when raise_exception then
    if sqlerrm <> 'split_locked' then raise; end if;
  end;
  set local role authenticated;
end;
$$;

-- 5. Eliminar el movimiento dividido desde una de sus partes.
do $$
declare
  part uuid;
  bal jsonb;
begin
  select t.id into part from public.household_transactions(500) t
  where t.split_id = pg_temp.v('split_id') and t.status = 'posted' limit 1;
  perform public.delete_transaction(part);
  bal := pg_temp.balances();
  if (bal ->> 'Presupuesto')::bigint <> 290000000
      or (bal ->> 'Ahorros')::bigint <> 500000000
      or (bal ->> 'Bolsillo')::bigint <> 200000000
      or pg_temp.flows() <> '0/10000000' or pg_temp.food_spent() <> 10000000 then
    raise exception 'al eliminar el dividido: % %', bal, pg_temp.flows();
  end if;
  if exists (select 1 from public.household_transactions(500) t
      where t.split_id = pg_temp.v('split_id')) then
    raise exception 'el dividido sigue en la lista';
  end if;
  -- No se borra: queda anulado, marcado y auditado.
  if (select count(*) from public.transactions t
      where t.split_id = pg_temp.v('split_id') and t.deleted_at is not null) <> 6
      or not exists (select 1 from public.audit_logs l
        where l.action = 'transaction_deleted') then
    raise exception 'eliminar no dejó rastro';
  end if;
  if public.delete_transaction(part) <> 0 then
    raise exception 'eliminó dos veces';
  end if;
end;
$$;

-- 3 y 6. Transferencia desde Bolsillo y Ahorros a Presupuesto; eliminarla.
do $$
declare
  tid uuid;
  bal jsonb;
  t_in uuid;
begin
  begin
    perform public.create_transfer_multi(jsonb_build_array(
      jsonb_build_object('account_id', pg_temp.v('budget'), 'amount_cents', 1000)
    ), pg_temp.v('budget'), public.bogota_today(), 'X', '', 'mov-transfer-same');
    raise exception 'aceptó transferir a la misma cuenta';
  exception when raise_exception then
    if sqlerrm <> 'same_account' then raise; end if;
  end;
  tid := public.create_transfer_multi(jsonb_build_array(
    jsonb_build_object('account_id', pg_temp.v('pocket'), 'amount_cents', 30000000),
    jsonb_build_object('account_id', pg_temp.v('savings'), 'amount_cents', 20000000)
  ), pg_temp.v('budget'), public.bogota_today(), 'Para el mes', 'nota',
    'mov-transfer-1');
  if public.create_transfer_multi('[]'::jsonb, pg_temp.v('budget'),
      public.bogota_today(), '', '', 'mov-transfer-1') <> tid then
    raise exception 'la misma clave transfirió otra vez';
  end if;
  bal := pg_temp.balances();
  if (bal ->> 'Presupuesto')::bigint <> 340000000
      or (bal ->> 'Ahorros')::bigint <> 480000000
      or (bal ->> 'Bolsillo')::bigint <> 170000000
      or pg_temp.flows() <> '0/10000000' then
    raise exception 'al transferir: % %', bal, pg_temp.flows();
  end if;
  select t.id into t_in from public.household_transactions(500) t
  where t.transfer_id = tid and t.direction = 'in';
  if (select amount_cents from public.transactions where id = t_in) <> 50000000 then
    raise exception 'la entrada no es la suma';
  end if;
  if public.delete_transaction(t_in) <> 3 then
    raise exception 'no eliminó las tres puntas';
  end if;
  bal := pg_temp.balances();
  if (bal ->> 'Presupuesto')::bigint <> 290000000
      or (bal ->> 'Ahorros')::bigint <> 500000000
      or (bal ->> 'Bolsillo')::bigint <> 200000000 then
    raise exception 'al eliminar la transferencia: %', bal;
  end if;
end;
$$;

-- Eliminar un pago fijo pagado lo deja pendiente; un movimiento de un
-- préstamo no se elimina; lo del banco no vuelve a entrar.
do $$
declare
  ob uuid;
  tx uuid;
  loan uuid;
  dis uuid;
begin
  ob := public.save_obligation(null, 'Arriendo', 100000000, 'housing', 'monthly',
    public.bogota_today(), pg_temp.v('budget'));
  tx := public.create_manual_transaction(pg_temp.v('budget'), 'expense',
    100000000, public.bogota_today(), 'Arriendo', 'housing', '', 'mov-rent-1');
  perform public.pay_obligation(ob, tx);
  perform public.delete_transaction(tx);
  if exists (select 1 from public.obligation_payments p where p.obligation_id = ob)
      or (select periods_done from public.obligations where id = ob) <> 0
      or (pg_temp.balances() ->> 'Presupuesto')::bigint <> 290000000 then
    raise exception 'el pago fijo no volvió a pendiente';
  end if;

  loan := public.create_loan('Ana', 1000000, pg_temp.v('pocket'),
    public.bogota_today(), null, '', '', 'mov-loan-1');
  select disbursement_transaction_id into dis from public.loans where id = loan;
  begin
    perform public.delete_transaction(dis);
    raise exception 'eliminó un desembolso';
  exception when raise_exception then
    if sqlerrm <> 'loan_movement' then raise; end if;
  end;
end;
$$;

-- 9. Hora: la lista trae occurred_at y ordena por ella dentro del día.
do $$
begin
  reset role;
  insert into public.transactions (household_id, account_id, source,
    idempotency_key, description_original, merchant_normalized, amount_cents,
    type, direction, occurred_on, occurred_at, classification)
  select a.household_id, a.id, 'email_alert', 'mov-hour-' || n, 'Banco ' || n,
    'banco', 1000, 'expense', 'out', public.bogota_today(),
    (public.bogota_today() + make_interval(hours => h)) at time zone 'America/Bogota',
    'unclassified'
  from public.financial_accounts a, (values (1, 8), (2, 7)) v(n, h)
  where a.id = pg_temp.v('budget');
  set local role authenticated;
  if (select t.description from public.household_transactions(500) t
      where t.description like 'Banco %' limit 1) <> 'Banco 1' then
    raise exception 'no ordena por la hora';
  end if;
  if (select count(*) from public.household_transactions(500) t
      where t.description like 'Banco %' and t.occurred_at is not null) <> 2 then
    raise exception 'la lista no trae la hora';
  end if;
end;
$$;

select 'Movimientos: todo correcto' as resultado;

rollback;
