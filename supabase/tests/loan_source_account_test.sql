-- Prueba de la cuenta de origen de un préstamo (ADR-024): al cambiarla, el
-- desembolso deja de descontarse de la cuenta anterior y se descuenta de la
-- nueva; el préstamo, su movimiento y su evento quedan en la misma cuenta;
-- lo pendiente y los abonos no cambian; no cuenta como gasto; queda en el
-- historial y en la auditoría; una cuenta ajena no vale; sin la cuenta (app
-- anterior) todo sigue igual; cancelar devuelve el dinero a la cuenta nueva
-- y un préstamo cancelado no se edita. Pegar en el SQL Editor después de
-- aplicar las migraciones; lo deshace todo al final. Si todo va bien
-- devuelve una fila con «Cuenta del préstamo: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000ae', 'a@nexo.test');

create temporary table lsrc_test (name text primary key, value text) on commit drop;
grant all on lsrc_test to authenticated;

create function pg_temp.balances() returns jsonb language sql as $$
  select jsonb_object_agg(x ->> 'name', (x ->> 'balance_cents')::bigint)
  from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x;
$$;
create function pg_temp.loan(p_id uuid) returns jsonb language sql as $$
  select x from jsonb_array_elements(public.household_loans() -> 'loans') x
  where x ->> 'id' = p_id::text;
$$;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ae';
  today date := public.bogota_today();
  bank uuid;
  pocket uuid;
  loan uuid;
  other_loan uuid;
  bal jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  bank := public.create_account('Banco', 'Banco', 'savings', 100000000,
    null, 'monthly_budget');
  pocket := public.create_account('Bolsillo', 'Banco', 'savings', 200000000,
    null, 'other');
  perform public.record_balance(bank, 100000000, today - 30);
  perform public.record_balance(pocket, 200000000, today - 30);

  -- Préstamo registrado desde el banco por error, con un abono al banco.
  loan := public.create_loan('Suegros', 30000000, bank, today - 5, null,
    'Préstamo', '', 'lsrc-loan-001');
  perform public.record_loan_repayment(loan, 10000000, bank, today - 2, '',
    'lsrc-repay-01');
  other_loan := public.create_loan('Hermano', 5000000, bank, today - 4, null,
    '', '', 'lsrc-loan-002');
  bal := pg_temp.balances();
  if (bal ->> 'Banco')::bigint <> 75000000
      or (bal ->> 'Bolsillo')::bigint <> 200000000 then
    raise exception 'antes de cambiar: %', bal;
  end if;
  insert into lsrc_test values ('bank', bank), ('pocket', pocket),
    ('loan', loan), ('other_loan', other_loan);
end;
$$;

-- Cambiar la cuenta de origen al bolsillo.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ae';
  bank uuid := (select value::uuid from lsrc_test where name = 'bank');
  pocket uuid := (select value::uuid from lsrc_test where name = 'pocket');
  loan uuid := (select value::uuid from lsrc_test where name = 'loan');
  l jsonb;
  bal jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.update_loan(loan, 'Suegros', null, 'Préstamo', '', pocket);
  bal := pg_temp.balances();
  -- El banco recupera los 300.000 (conserva el abono); el bolsillo los pierde.
  if (bal ->> 'Banco')::bigint <> 105000000
      or (bal ->> 'Bolsillo')::bigint <> 170000000 then
    raise exception 'después de cambiar: %', bal;
  end if;
  l := pg_temp.loan(loan);
  if l ->> 'source_account_id' <> pocket::text
      or l ->> 'source_account_name' <> 'Bolsillo'
      or (l ->> 'pending_cents')::bigint <> 20000000
      or (l ->> 'principal_cents')::bigint <> 30000000 then
    raise exception 'préstamo: %', l;
  end if;
  if not exists (select 1 from jsonb_array_elements(l -> 'events') e
      where e ->> 'kind' = 'disbursed' and e ->> 'account_id' = pocket::text) then
    raise exception 'evento de desembolso: %', l -> 'events';
  end if;
  if not exists (select 1 from jsonb_array_elements(l -> 'events') e
      where e ->> 'kind' = 'repayment' and e ->> 'account_id' = bank::text) then
    raise exception 'el abono debe seguir en el banco: %', l -> 'events';
  end if;
  -- No es gasto ni ingreso.
  if (public.financial_snapshot() ->> 'income_cents')::bigint <> 0
      or (public.financial_snapshot() ->> 'expense_cents')::bigint <> 0 then
    raise exception 'contó como gasto o ingreso: %', public.financial_snapshot();
  end if;

  -- Una cuenta que no es del hogar no vale.
  begin
    perform public.update_loan(loan, 'Suegros', null, '', '',
      '00000000-0000-4000-8000-00000000dead');
    raise exception 'aceptó una cuenta ajena';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;

  -- Sin la cuenta (app anterior), la cuenta no cambia.
  perform public.update_loan(loan, 'Suegros', null, 'Préstamo', 'Nota');
  if pg_temp.loan(loan) ->> 'source_account_id' <> pocket::text then
    raise exception 'sin cuenta cambió la cuenta';
  end if;
end;
$$;

-- Movimiento, historial y auditoría.
do $$
declare
  bank uuid := (select value::uuid from lsrc_test where name = 'bank');
  pocket uuid := (select value::uuid from lsrc_test where name = 'pocket');
  loan uuid := (select value::uuid from lsrc_test where name = 'loan');
  n int;
begin
  select count(*) into n from public.transactions t
  join public.loans l on l.disbursement_transaction_id = t.id
  where l.id = loan and t.account_id = pocket and t.status = 'posted';
  if n <> 1 then
    raise exception 'el desembolso debe estar en el bolsillo';
  end if;
  select count(*) into n from public.audit_logs g
  where g.action = 'loan_source_changed' and g.details ->> 'loan_id' = loan::text
    and g.details -> 'account_id' = jsonb_build_array(bank, pocket);
  if n <> 1 then
    raise exception 'auditoría: %', n;
  end if;
  select count(*) into n from public.loan_events e
  where e.loan_id = loan and e.kind = 'updated'
    and e.details -> 'before' ->> 'source_account_id' = bank::text
    and e.details -> 'after' ->> 'source_account_id' = pocket::text;
  if n <> 1 then
    raise exception 'historial: %', n;
  end if;
end;
$$;

-- Cancelar después de cambiar devuelve el dinero a la cuenta nueva; un
-- préstamo cancelado no se edita.
do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ae';
  bank uuid := (select value::uuid from lsrc_test where name = 'bank');
  pocket uuid := (select value::uuid from lsrc_test where name = 'pocket');
  other_loan uuid := (select value::uuid from lsrc_test where name = 'other_loan');
  bal jsonb;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.update_loan(other_loan, 'Hermano', null, '', '', pocket);
  bal := pg_temp.balances();
  if (bal ->> 'Banco')::bigint <> 110000000
      or (bal ->> 'Bolsillo')::bigint <> 165000000 then
    raise exception 'segundo cambio: %', bal;
  end if;
  perform public.cancel_loan(other_loan);
  bal := pg_temp.balances();
  if (bal ->> 'Banco')::bigint <> 110000000
      or (bal ->> 'Bolsillo')::bigint <> 170000000 then
    raise exception 'cancelar: %', bal;
  end if;
  begin
    perform public.update_loan(other_loan, 'Hermano', null, '', '', bank);
    raise exception 'editó un préstamo cancelado';
  exception when others then
    if sqlerrm <> 'loan_not_active' then raise; end if;
  end;
end;
$$;

select 'Cuenta del préstamo: todo correcto' as resultado;

rollback;
