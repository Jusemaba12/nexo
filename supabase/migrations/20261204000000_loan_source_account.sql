-- NEXO, cuenta de origen de un préstamo (ADR-024).
--
-- Aplicar después de 20261203000000_balance_as_of.sql. Al editar un
-- préstamo se puede corregir la cuenta de la que salió el dinero: cambian a
-- la vez el préstamo, su movimiento de desembolso y el evento «disbursed»,
-- así el valor deja de descontarse de la cuenta anterior y se descuenta de
-- la nueva (con la regla de siempre del saldo confirmado, ADR-023). El
-- valor, la fecha y los abonos no cambian; nada se borra y el cambio queda
-- en loan_events (antes y después) y en audit_logs. Un préstamo cancelado
-- no se edita. Sin la cuenta (apps anteriores) funciona como antes.

drop function public.update_loan(uuid, text, date, text, text);

create function public.update_loan(
  p_loan_id uuid,
  p_borrower_name text,
  p_due_on date,
  p_description text,
  p_notes text,
  p_source_account_id uuid default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
  hid uuid := public.current_household_id();
  loan public.loans;
  account public.financial_accounts;
  new_source uuid;
begin
  select * into loan from public.loans l
  where l.id = p_loan_id and l.household_id = hid
  for update;
  if loan.id is null then
    raise exception 'loan_not_found';
  end if;
  if loan.status = 'cancelled' then
    raise exception 'loan_not_active';
  end if;
  if char_length(trim(coalesce(p_borrower_name, ''))) not between 1 and 60 then
    raise exception 'invalid_name';
  end if;
  if p_due_on is not null and p_due_on < loan.lent_on then
    raise exception 'invalid_due_date';
  end if;
  if char_length(trim(coalesce(p_description, ''))) > 200
      or char_length(trim(coalesce(p_notes, ''))) > 500 then
    raise exception 'invalid_text';
  end if;
  new_source := loan.source_account_id;
  if p_source_account_id is not null
      and p_source_account_id <> loan.source_account_id then
    account := public.household_account(p_source_account_id);
    new_source := account.id;
  end if;

  update public.loans l set
    borrower_name = trim(p_borrower_name),
    due_on = p_due_on,
    description = trim(coalesce(p_description, '')),
    notes = trim(coalesce(p_notes, '')),
    source_account_id = new_source
  where l.id = loan.id;

  if new_source <> loan.source_account_id then
    update public.transactions t set account_id = new_source
    where t.id = loan.disbursement_transaction_id;
    update public.loan_events e set account_id = new_source
    where e.loan_id = loan.id and e.kind = 'disbursed';
    insert into public.audit_logs (household_id, actor_id, action, details)
    values (hid, uid, 'loan_source_changed', jsonb_build_object(
      'loan_id', loan.id,
      'transaction_id', loan.disbursement_transaction_id,
      'account_id', jsonb_build_array(loan.source_account_id, new_source)));
  end if;

  insert into public.loan_events
    (household_id, loan_id, kind, occurred_on, details, actor_id)
  values (hid, loan.id, 'updated', public.bogota_today(), jsonb_build_object(
    'before', jsonb_build_object('borrower', loan.borrower_name,
      'due_on', loan.due_on, 'description', loan.description, 'notes', loan.notes,
      'source_account_id', loan.source_account_id),
    'after', jsonb_build_object('borrower', trim(p_borrower_name),
      'due_on', p_due_on, 'description', trim(coalesce(p_description, '')),
      'notes', trim(coalesce(p_notes, '')), 'source_account_id', new_source)
  ), uid);
end;
$$;

revoke execute on function public.update_loan(uuid, text, date, text, text, uuid)
  from public, anon;
grant execute on function public.update_loan(uuid, text, date, text, text, uuid)
  to authenticated;
