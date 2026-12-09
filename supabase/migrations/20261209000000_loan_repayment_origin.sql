-- NEXO, devoluciones de préstamos a la cuenta de origen (ADR-025).
--
-- Aplicar después de 20261204000000_loan_source_account.sql.
--
-- Causa: cuando la devolución llega por el banco (un ingreso), solo se podía
-- pasar a un préstamo cuyo pendiente alcanzara el ingreso completo. Si una
-- transferencia pagaba varios préstamos, no había cómo y se registraban los
-- abonos a mano: el ingreso seguía contando como ingreso del mes y el
-- dinero entraba dos veces. Además, un abono podía ir a una cuenta distinta
-- de la de origen.
--
-- 1. Un abono registrado a mano entra siempre a la cuenta de origen del
--    préstamo (`not_source_account`). Sin cambios para las apps anteriores
--    que pasan un ingreso con p_transaction_id.
-- 2. record_loan_repayments_from_income: un ingreso se reparte entre uno o
--    varios préstamos. La suma tiene que ser el ingreso (`amount_mismatch`);
--    el ingreso queda anulado (no se borra) y cada abono entra a la cuenta
--    de origen de su préstamo, con la fecha y la hora del ingreso. Con la
--    misma clave no se duplica. Ningún abono cuenta como ingreso ni gasto.

create or replace function public.record_loan_repayment(
  p_loan_id uuid,
  p_amount_cents bigint,
  p_account_id uuid,
  p_received_on date,
  p_description text,
  p_idempotency_key text,
  p_transaction_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  account public.financial_accounts := public.household_account(p_account_id);
  loan public.loans;
  source_tx public.transactions;
  received date := p_received_on;
  received_at timestamptz;
  v_description text := trim(coalesce(p_description, ''));
  pending bigint;
  tid uuid;
  eid uuid;
begin
  select * into loan from public.loans l
  where l.id = p_loan_id and l.household_id = hid
  for update;
  if loan.id is null then
    raise exception 'loan_not_found';
  end if;
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 100 then
    raise exception 'invalid_idempotency_key';
  end if;

  select e.id into eid from public.loan_events e
  join public.transactions t on t.id = e.transaction_id
  where e.loan_id = loan.id and t.idempotency_key = 'loan-repay:' || p_idempotency_key;
  if eid is not null then
    return eid;
  end if;

  if loan.status <> 'active' then
    raise exception 'loan_not_active';
  end if;
  -- El dinero vuelve a la cuenta de la que salió (ADR-025).
  if p_transaction_id is null and account.id <> loan.source_account_id then
    raise exception 'not_source_account';
  end if;
  if p_amount_cents is null or p_amount_cents <= 0 then
    raise exception 'invalid_amount';
  end if;
  pending := public.loan_pending_cents(loan.id);
  if p_amount_cents > pending then
    raise exception 'over_pending';
  end if;
  if char_length(v_description) > 200 then
    raise exception 'invalid_text';
  end if;

  if p_transaction_id is not null then
    source_tx := public.take_loan_source_transaction(
      p_transaction_id, 'income', account.id, p_amount_cents);
    received := source_tx.occurred_on;
    received_at := source_tx.occurred_at;
    if v_description = '' then
      v_description := source_tx.description_original;
    end if;
  end if;
  if received is null or received > public.bogota_today() or received < loan.lent_on then
    raise exception 'invalid_date';
  end if;

  insert into public.transactions (
    household_id, account_id, source, idempotency_key, description_original,
    merchant_normalized, amount_cents, type, direction, occurred_on,
    occurred_at, classification, created_by
  ) values (
    hid, account.id, 'manual', 'loan-repay:' || p_idempotency_key,
    case when v_description = '' then 'Abono de ' || loan.borrower_name
      else v_description end,
    '', p_amount_cents, 'loan_repayment', 'in', received, received_at, 'user', uid
  )
  returning id into tid;

  insert into public.loan_events (
    household_id, loan_id, kind, amount_cents, account_id, transaction_id,
    occurred_on, description, details, actor_id
  ) values (
    hid, loan.id, 'repayment', p_amount_cents, account.id, tid, received,
    v_description, jsonb_build_object('from_transaction_id', p_transaction_id),
    uid
  )
  returning id into eid;

  if pending - p_amount_cents = 0 then
    update public.loans l set status = 'repaid', closed_at = clock_timestamp()
    where l.id = loan.id;
  end if;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'loan_repayment', jsonb_build_object(
    'loan_id', loan.id, 'amount_cents', p_amount_cents, 'transaction_id', tid,
    'account_id', account.id));
  return eid;
end;
$$;

-- Repartir un ingreso (normalmente del banco) entre préstamos. p_items:
-- [{"loan_id": "…", "amount_cents": 100000}, …]. Devuelve cuántos abonos
-- quedaron.
create function public.record_loan_repayments_from_income(
  p_transaction_id uuid,
  p_items jsonb,
  p_idempotency_key text
)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  tx public.transactions;
  item jsonb;
  loan public.loans;
  amount bigint;
  total bigint := 0;
  n int := 0;
  eid uuid;
  ev public.loan_events;
  v_description text;
begin
  if char_length(coalesce(p_idempotency_key, '')) not between 8 and 90 then
    raise exception 'invalid_idempotency_key';
  end if;
  -- La misma clave no repite el reparto.
  select count(*) into n from public.transactions t
  where t.household_id = hid
    and t.idempotency_key like 'loan-repay:' || p_idempotency_key || ':%';
  if n > 0 then
    return n;
  end if;

  if jsonb_typeof(p_items) is distinct from 'array'
      or jsonb_array_length(p_items) not between 1 and 20 then
    raise exception 'invalid_items';
  end if;
  if (select count(distinct x ->> 'loan_id') from jsonb_array_elements(p_items) x)
      <> jsonb_array_length(p_items) then
    raise exception 'invalid_items';
  end if;
  for item in select * from jsonb_array_elements(p_items) loop
    amount := (item ->> 'amount_cents')::bigint;
    if amount is null or amount <= 0 then
      raise exception 'invalid_amount';
    end if;
    total := total + amount;
  end loop;

  select * into tx from public.transactions t
  where t.id = p_transaction_id and t.household_id = hid
  for update;
  if tx.id is null then
    raise exception 'transaction_not_found';
  end if;
  if tx.status <> 'posted' or tx.type <> 'income' then
    raise exception 'not_convertible';
  end if;
  if total <> tx.amount_cents then
    raise exception 'amount_mismatch';
  end if;

  -- El ingreso deja de contar: queda anulado y lo reemplazan los abonos.
  update public.transactions t
  set status = 'reversed', reversed_at = clock_timestamp(), reversed_by = uid
  where t.id = tx.id;
  v_description := left(trim(tx.description_original), 200);

  n := 0;
  for item in select * from jsonb_array_elements(p_items) loop
    n := n + 1;
    select * into loan from public.loans l
    where l.id = (item ->> 'loan_id')::uuid and l.household_id = hid;
    if loan.id is null then
      raise exception 'loan_not_found';
    end if;
    eid := public.record_loan_repayment(
      loan.id, (item ->> 'amount_cents')::bigint, loan.source_account_id,
      tx.occurred_on, v_description, p_idempotency_key || ':' || n, null);
    select * into ev from public.loan_events e where e.id = eid;
    update public.transactions t set occurred_at = tx.occurred_at
    where t.id = ev.transaction_id;
    update public.loan_events e
    set details = e.details || jsonb_build_object('from_transaction_id', tx.id)
    where e.id = eid;
  end loop;

  insert into public.audit_logs (household_id, actor_id, action, details)
  values (hid, uid, 'income_to_loan_repayments', jsonb_build_object(
    'transaction_id', tx.id, 'amount_cents', tx.amount_cents,
    'items', p_items));
  return n;
end;
$$;

revoke execute on function public.record_loan_repayments_from_income(uuid, jsonb, text)
  from public, anon;
grant execute on function public.record_loan_repayments_from_income(uuid, jsonb, text)
  to authenticated;
