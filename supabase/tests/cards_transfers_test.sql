-- Prueba de tarjetas de crédito y transferencias entre cuentas: la compra
-- con tarjeta es gasto una sola vez, pagar la tarjeta no es gasto, los
-- totales separan disponible y deuda, anular una transferencia anula sus dos
-- lados y no se mueve plata hacia otro hogar. Pegar en el SQL Editor después
-- de aplicar las migraciones; lo deshace todo al final. Si todo va bien
-- devuelve una fila con «Tarjetas y transferencias: todo correcto».

begin;

insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a2', 'a@nexo.test'),
  ('00000000-0000-4000-8000-0000000000c2', 'c@nexo.test');

do $$
declare
  a constant uuid := '00000000-0000-4000-8000-0000000000a2';
  c constant uuid := '00000000-0000-4000-8000-0000000000c2';
  nu uuid;
  nequi uuid;
  card uuid;
  other_account uuid;
  transfer uuid;
  again uuid;
  snap jsonb;
  today date := public.bogota_today();
  n int;

  function_result bigint;
begin
  set local role authenticated;
  perform set_config('request.jwt.claims',
    json_build_object('sub', a, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar A');

  -- Nu con $3.000.000, Nequi con $200.000 y una tarjeta que debe $500.000.
  nu := public.create_account('Nu', 'Nu', 'savings', 300000000);
  nequi := public.create_account('Nequi', 'Nequi', 'savings', 20000000);
  card := public.create_account(
    'Tarjeta', 'Davivienda', 'credit_card', -50000000, 300000000);
  perform public.set_credit_limit(card, 400000000);
  begin
    perform public.create_account('Ahorros 2', '', 'savings', 0, 100);
    raise exception 'aceptó cupo al crear una cuenta de ahorros';
  exception when others then
    if sqlerrm <> 'invalid_type' then raise; end if;
  end;

  snap := public.financial_snapshot();
  if (snap ->> 'available_cents')::bigint <> 320000000 then
    raise exception 'disponible inicial: %', snap ->> 'available_cents';
  end if;
  if (snap ->> 'credit_debt_cents')::bigint <> 50000000 then
    raise exception 'deuda inicial: %', snap ->> 'credit_debt_cents';
  end if;
  if (snap ->> 'total_cents')::bigint <> 270000000 then
    raise exception 'neto inicial: %', snap ->> 'total_cents';
  end if;
  select (e ->> 'credit_limit_cents')::bigint into function_result
  from jsonb_array_elements(snap -> 'accounts') e where e ->> 'id' = card::text;
  if function_result <> 400000000 then
    raise exception 'cupo de la tarjeta: %', function_result;
  end if;

  -- Compra de $100.000 con la tarjeta: es gasto y sube la deuda.
  perform public.create_manual_transaction(
    card, 'expense', 10000000, today, 'Restaurante', null, '', 'clave-compra-1');
  snap := public.financial_snapshot();
  if (snap ->> 'credit_debt_cents')::bigint <> 60000000 then
    raise exception 'deuda tras compra: %', snap ->> 'credit_debt_cents';
  end if;
  if (snap ->> 'expense_cents')::bigint <> 10000000 then
    raise exception 'gasto tras compra: %', snap ->> 'expense_cents';
  end if;

  -- Pagar $600.000 de la tarjeta desde Nu: baja el disponible y la deuda,
  -- pero no es gasto.
  transfer := public.create_transfer(
    nu, card, 60000000, today, 'Pago tarjeta', '', 'clave-pago-1');
  snap := public.financial_snapshot();
  if (snap ->> 'credit_debt_cents')::bigint <> 0 then
    raise exception 'deuda tras pagar: %', snap ->> 'credit_debt_cents';
  end if;
  if (snap ->> 'available_cents')::bigint <> 260000000 then
    raise exception 'disponible tras pagar: %', snap ->> 'available_cents';
  end if;
  if (snap ->> 'expense_cents')::bigint <> 10000000 then
    raise exception 'el pago contó como gasto: %', snap ->> 'expense_cents';
  end if;
  if (snap ->> 'income_cents')::bigint <> 0 then
    raise exception 'el pago contó como ingreso: %', snap ->> 'income_cents';
  end if;

  -- La misma clave no duplica la transferencia.
  again := public.create_transfer(
    nu, card, 60000000, today, 'Pago tarjeta', '', 'clave-pago-1');
  if again <> transfer then raise exception 'la clave duplicó el pago'; end if;
  select count(*) into n from public.transactions where transfer_id = transfer;
  if n <> 2 then raise exception 'la transferencia tiene % lados', n; end if;

  -- Mover plata de Nequi a Nu no cambia el disponible ni es ingreso.
  perform public.create_transfer(
    nequi, nu, 5000000, today, 'Pasar a Nu', '', 'clave-mover-1');
  snap := public.financial_snapshot();
  if (snap ->> 'available_cents')::bigint <> 260000000 then
    raise exception 'mover entre cuentas cambió el disponible: %',
      snap ->> 'available_cents';
  end if;
  if (snap ->> 'income_cents')::bigint <> 0 then
    raise exception 'mover entre cuentas contó como ingreso';
  end if;

  -- Errores: misma cuenta, importe cero y categoría en una transferencia.
  begin
    perform public.create_transfer(nu, nu, 100, today, '', '', 'clave-mala-1');
    raise exception 'aceptó una transferencia a la misma cuenta';
  exception when others then
    if sqlerrm <> 'same_account' then raise; end if;
  end;
  begin
    perform public.create_transfer(nu, card, 0, today, '', '', 'clave-mala-2');
    raise exception 'aceptó una transferencia de cero';
  exception when others then
    if sqlerrm <> 'invalid_amount' then raise; end if;
  end;
  begin
    perform public.annotate_transaction(
      (select id from public.transactions
       where transfer_id = transfer and direction = 'out'),
      'food', '');
    raise exception 'aceptó categoría en una transferencia';
  exception when others then
    if sqlerrm <> 'invalid_category' then raise; end if;
  end;
  begin
    perform public.set_credit_limit(nu, 100);
    raise exception 'aceptó cupo en una cuenta de ahorros';
  exception when others then
    if sqlerrm <> 'invalid_type' then raise; end if;
  end;

  -- Anular el pago anula los dos lados: vuelve la deuda y el disponible.
  perform public.reverse_transaction(
    (select id from public.transactions
     where transfer_id = transfer and direction = 'in'));
  select count(*) into n from public.transactions
  where transfer_id = transfer and status = 'reversed';
  if n <> 2 then raise exception 'se anularon % lados del pago', n; end if;
  snap := public.financial_snapshot();
  if (snap ->> 'credit_debt_cents')::bigint <> 60000000 then
    raise exception 'deuda tras anular el pago: %', snap ->> 'credit_debt_cents';
  end if;
  if (snap ->> 'available_cents')::bigint <> 320000000 then
    raise exception 'disponible tras anular: %', snap ->> 'available_cents';
  end if;

  -- C no puede mover plata desde ni hacia las cuentas de A.
  perform set_config('request.jwt.claims',
    json_build_object('sub', c, 'role', 'authenticated')::text, true);
  perform public.create_household('Hogar C');
  other_account := public.create_account('Efectivo', '', 'cash', 100000);
  begin
    perform public.create_transfer(
      other_account, nu, 100, today, '', '', 'clave-intrusa-1');
    raise exception 'C transfirió a una cuenta de A';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;
  begin
    perform public.create_transfer(
      nu, other_account, 100, today, '', '', 'clave-intrusa-2');
    raise exception 'C sacó plata de una cuenta de A';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;
  begin
    perform public.set_credit_limit(card, 1);
    raise exception 'C cambió el cupo de A';
  exception when others then
    if sqlerrm <> 'account_not_found' then raise; end if;
  end;
end;
$$;

-- Solo se llega aquí si no falló nada.
select 'Tarjetas y transferencias: todo correcto' as resultado;

rollback;
