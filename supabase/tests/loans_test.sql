-- Prueba de los préstamos: prestar baja el saldo de la cuenta de origen sin
-- contar como gasto; un abono vuelve a la cuenta de origen (no a otra,
-- ADR-025) sin contar como ingreso; lo pendiente baja; no se abona más de lo que
-- falta; vencidos, recuperados, anular un abono, cancelar, pasar un gasto o
-- un ingreso existente al préstamo, idempotencia, los movimientos de un
-- préstamo no se anulan sueltos y otro hogar no ve ni toca nada. Pegar en
-- el SQL Editor después de aplicar las migraciones; lo deshace todo al
-- final. Si todo va bien devuelve una fila con «Préstamos: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000ab', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000cb', 'c@nexo.test');

create temporary table loan_test (name text primary key, value text) on commit drop;
grant all on loan_test to authenticated;

create function pg_temp.balance(p_account uuid) returns bigint language sql as $$
  select (x ->> 'balance_cents')::bigint
  from jsonb_array_elements(public.financial_snapshot() -> 'accounts') x
  where x ->> 'id' = p_account::text;
$$;
create function pg_temp.loan(p_id uuid) returns jsonb language sql as $$
  select x from jsonb_array_elements(public.household_loans() -> 'loans') x
  where x ->> 'id' = p_id::text;
$$;

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000ab';
  today date := public.bogota_today();
  bank uuid;
  nu uuid;
  loan uuid;
  again uuid;
  old_loan uuid;
  small uuid;
  ev uuid;
  ev2 uuid;
  expense_tx uuid;
  income_tx uuid;
  snap jsonb;
  l jsonb;
  n int;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');
  bank := public.create_account('Bancolombia', 'Bancolombia', 'savings', 200000000);
  nu := public.create_account('Nu', 'Nu', 'savings', 100000000);
  perform pg_sleep(0.02);

  -- Prestan $500.000 desde Bancolombia, para devolver en 30 días.
  loan := public.create_loan('Carlos', 50000000, bank, today, today + 30,
    'Arreglo del carro', '', 'clave-prestamo-1');
  again := public.create_loan('Carlos', 50000000, bank, today, today + 30,
    'Arreglo del carro', '', 'clave-prestamo-1');
  if again <> loan then
    raise exception 'el préstamo se duplicó';
  end if;
  snap := public.financial_snapshot();
  if pg_temp.balance(bank) <> 150000000
    or (snap ->> 'expense_cents')::bigint <> 0 then
    raise exception 'desembolso: saldo %, gasto %', pg_temp.balance(bank),
      snap ->> 'expense_cents';
  end if;
  l := pg_temp.loan(loan);
  if l ->> 'status' <> 'active' or (l ->> 'pending_cents')::bigint <> 50000000
    or jsonb_array_length(l -> 'events') <> 2 then
    raise exception 'préstamo nuevo: %', l;
  end if;

  -- El abono no puede entrar a otra cuenta: vuelve a la de origen.
  begin
    perform public.record_loan_repayment(loan, 20000000, nu, today, '',
      'clave-abono-otra');
    raise exception 'aceptó un abono a otra cuenta';
  exception when others then
    if sqlerrm <> 'not_source_account' then raise; end if;
  end;
  -- Carlos devuelve $200.000 al banco, de donde salió.
  ev := public.record_loan_repayment(loan, 20000000, bank, today, '',
    'clave-abono-1');
  ev2 := public.record_loan_repayment(loan, 20000000, bank, today, '',
    'clave-abono-1');
  if ev2 <> ev then
    raise exception 'el abono se duplicó';
  end if;
  snap := public.financial_snapshot();
  l := pg_temp.loan(loan);
  if pg_temp.balance(nu) <> 100000000 or pg_temp.balance(bank) <> 170000000
    or (snap ->> 'income_cents')::bigint <> 0
    or (l ->> 'pending_cents')::bigint <> 30000000
    or (l ->> 'recovered_cents')::bigint <> 20000000
    or l ->> 'status' <> 'partial' then
    raise exception 'abono: nu %, ingresos %, préstamo %', pg_temp.balance(nu),
      snap ->> 'income_cents', l;
  end if;

  -- No se abona más de lo que falta.
  begin
    perform public.record_loan_repayment(loan, 30000001, bank, today, '',
      'clave-abono-demas');
    raise exception 'aceptó un abono mayor a lo pendiente';
  exception when others then
    if sqlerrm <> 'over_pending' then raise; end if;
  end;

  -- No se cancela con abonos, ni se anula suelto su movimiento.
  begin
    perform public.cancel_loan(loan);
    raise exception 'canceló un préstamo con abonos';
  exception when others then
    if sqlerrm <> 'has_repayments' then raise; end if;
  end;
  begin
    perform public.reverse_transaction(
      (select transaction_id from public.loan_events where id = ev));
    raise exception 'anuló suelto el movimiento de un abono';
  exception when others then
    if sqlerrm <> 'loan_movement' then raise; end if;
  end;

  -- El resto llega y queda recuperado; anular el último abono lo reactiva.
  ev2 := public.record_loan_repayment(loan, 30000000, bank, today, 'Pago final',
    'clave-abono-2');
  l := pg_temp.loan(loan);
  if l ->> 'status' <> 'repaid' or (l ->> 'pending_cents')::bigint <> 0 then
    raise exception 'pago total: %', l;
  end if;
  begin
    perform public.record_loan_repayment(loan, 100, nu, today, '',
      'clave-abono-cerrado');
    raise exception 'abonó a un préstamo recuperado';
  exception when others then
    if sqlerrm <> 'loan_not_active' then raise; end if;
  end;
  perform public.reverse_loan_repayment(ev2);
  l := pg_temp.loan(loan);
  if l ->> 'status' <> 'partial' or (l ->> 'pending_cents')::bigint <> 30000000
    or pg_temp.balance(bank) <> 170000000 then
    raise exception 'anular el abono: %, saldo %', l, pg_temp.balance(bank);
  end if;
  begin
    perform public.reverse_loan_repayment(ev2);
    raise exception 'anuló dos veces el mismo abono';
  exception when others then
    if sqlerrm <> 'not_reversible' then raise; end if;
  end;

  -- Un préstamo de hace 20 días que debían devolver ayer está vencido.
  old_loan := public.create_loan('Laura', 10000000, bank, today - 20, today - 1,
    '', '', 'clave-prestamo-viejo');
  if pg_temp.loan(old_loan) ->> 'status' <> 'overdue'
    or (public.household_loans() -> 'summary' ->> 'overdue_count')::int <> 1 then
    raise exception 'vencido: %', pg_temp.loan(old_loan);
  end if;
  begin
    perform public.create_loan('Laura', 100, bank, today, today - 1, '', '',
      'clave-fecha-mala');
    raise exception 'aceptó devolver antes de prestar';
  exception when others then
    if sqlerrm <> 'invalid_due_date' then raise; end if;
  end;

  -- Cancelar uno sin abonos devuelve el desembolso al saldo. (El de Laura
  -- es anterior al saldo confirmado al crear la cuenta: no lo cambia.)
  small := public.create_loan('Pedro', 5000000, bank, today, null, '', '',
    'clave-prestamo-error');
  if pg_temp.balance(bank) <> 165000000 then
    raise exception 'antes de cancelar: %', pg_temp.balance(bank);
  end if;
  perform public.cancel_loan(small);
  if pg_temp.balance(bank) <> 170000000
    or pg_temp.loan(small) ->> 'status' <> 'cancelled'
    or (pg_temp.loan(small) ->> 'pending_cents')::bigint <> 0 then
    raise exception 'cancelar: saldo %, préstamo %', pg_temp.balance(bank),
      pg_temp.loan(small);
  end if;

  -- Un gasto que llegó por correo pasa a ser un préstamo: deja de contar
  -- como gasto y el saldo no cambia dos veces.
  expense_tx := public.create_manual_transaction(nu, 'expense', 7000000, today,
    'Transferencia a Ana', null, '', 'clave-gasto-ana');
  if (public.financial_snapshot() ->> 'expense_cents')::bigint <> 7000000 then
    raise exception 'el gasto no contó';
  end if;
  loan := public.create_loan('Ana', 7000000, nu, today, null, '', '',
    'clave-prestamo-ana', expense_tx);
  snap := public.financial_snapshot();
  if (snap ->> 'expense_cents')::bigint <> 0 or pg_temp.balance(nu) <> 93000000
    or (select status from public.transactions where id = expense_tx) <> 'reversed'
    or pg_temp.loan(loan) ->> 'description' <> 'Transferencia a Ana' then
    raise exception 'pasar el gasto: gasto %, saldo nu %', snap ->> 'expense_cents',
      pg_temp.balance(nu);
  end if;
  -- Y un ingreso que llegó pasa a ser el abono.
  income_tx := public.create_manual_transaction(nu, 'income', 7000000, today,
    'Transferencia de Ana', null, '', 'clave-ingreso-ana');
  perform public.record_loan_repayment(loan, 7000000, nu, today, '',
    'clave-abono-ana', income_tx);
  snap := public.financial_snapshot();
  if (snap ->> 'income_cents')::bigint <> 0 or pg_temp.balance(nu) <> 100000000
    or pg_temp.loan(loan) ->> 'status' <> 'repaid' then
    raise exception 'pasar el ingreso: ingresos %, saldo nu %, préstamo %',
      snap ->> 'income_cents', pg_temp.balance(nu), pg_temp.loan(loan);
  end if;
  begin
    perform public.create_loan('Ana', 7000000, nu, today, null, '', '',
      'clave-prestamo-ana-2', expense_tx);
    raise exception 'usó dos veces el mismo gasto';
  exception when others then
    if sqlerrm <> 'not_convertible' then raise; end if;
  end;

  -- Editar deja historial; los datos para proyectar traen lo pendiente.
  perform public.update_loan(old_loan, 'Laura M.', today + 5, 'Mercado', 'Paga en diciembre');
  l := pg_temp.loan(old_loan);
  if l ->> 'borrower' <> 'Laura M.' or l ->> 'status' <> 'active'
    or not exists (select 1 from jsonb_array_elements(l -> 'events') e
      where e ->> 'kind' = 'updated') then
    raise exception 'editar: %', l;
  end if;
  select count(*) into n
  from jsonb_array_elements(public.projection_inputs() -> 'loans') x;
  if n <> 2 or (public.household_loans() -> 'summary' ->> 'pending_cents')::bigint
      <> 40000000 then
    raise exception 'pendiente total: %, préstamos para proyectar %',
      public.household_loans() -> 'summary', n;
  end if;
  insert into loan_test values ('loan', old_loan);
end;
$$;

-- Otro hogar no ve ni toca los préstamos.
do $$
declare
  c constant uuid := '00000000-0000-4000-8000-0000000000cb';
  loan uuid := (select value from loan_test where name = 'loan')::uuid;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  if jsonb_array_length(public.household_loans() -> 'loans') <> 0 then
    raise exception 'otro hogar ve préstamos';
  end if;
  begin
    perform public.cancel_loan(loan);
    raise exception 'otro hogar canceló un préstamo';
  exception when others then
    if sqlerrm <> 'loan_not_found' then raise; end if;
  end;
  if exists (select 1 from public.loans) then
    raise exception 'otro hogar lee la tabla de préstamos';
  end if;
end;
$$;

select 'Préstamos: todo correcto' as resultado;

rollback;
